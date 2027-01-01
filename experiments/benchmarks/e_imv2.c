/*
 * e_imv2.c — E-IMV2 (Phase 7): re-test of the IMV composition claim at its
 * NATIVE design point — a CHAINED (separate-chaining, dependent-address)
 * hash table — after e-imv (phase6) tested only an open-addressing
 * linear-probe table, an invalid refutation per RT-ext2 §2.2 / SYNTHESIS
 * Addendum 6 item 1.
 *
 * DESIGN POINT (fixed before measurement, phase7/raw/e_imv2_prereg.md):
 *   - Separate chaining: bucket header array of node pointers + node chains.
 *     Every hop after the bucket head is a DEPENDENT load: the next-node
 *     pointer lives inside the current node's cache line, so the address of
 *     hop t+1 exists only after hop t returns.  This is the dependent-address
 *     class where e-law2x's E1 (and Chen'04/AMAC/IMV in print) place the
 *     batch×prefetch composition.
 *   - A one-key-per-node chain structurally defeats SIMD (each in-flight
 *     lookup's node sits at a different address — a gather, not a vector).
 *     Per the mission, a SIMD-friendly chained variant is used and declared:
 *     4-key SoA nodes (IMV's Fig-4 tuple-node shape), 64-byte aligned, one
 *     CMEQ compares the probe key against a node's 4 chain keys.  The
 *     dependent `next` chase is fully preserved.
 *   - Primary table: 2^21 keys → ~36 MB of nodes + 0.5 MB bucket headers
 *     (32 MB-class, above M3's 16 MB L2 ⇒ DRAM regime).  Secondary table
 *     (RT-ext2 falsifier asks ≥2 table sizes): 2^22 keys ≈ 72 MB nodes.
 *   - 2^21 probes, 25% hit design (hits drawn from inserted keys, misses
 *     random u32 ≠ sentinel), shuffled probe order.
 *   - Batch structure (issue-then-use, the AMAC/group-prefetch/IMV class):
 *     probes processed in batches of k; each round first STAGES every
 *     in-flight lookup's pending dependent load, then a use phase
 *     compares/advances.  k ∈ {1,4,8,16} swept; k=1 is the e-law2x-predicted
 *     null class (single dependent chain, no issue window), k≥4 is where the
 *     E1 class turned on.
 *
 * ARMS — four separate noinline functions generated from ONE macro, so the
 * four bodies are structurally identical and any two differ ONLY in the
 * compile-time compare mechanism and the prefetch instruction:
 *   A  probe_A  scalar 4-compare, no prefetch        (baseline)
 *   B  probe_B  NEON 4-key CMEQ per node, no prefetch (SIMD effect)
 *   C  probe_C  B + prefetch of the next chain node   (IMV composition claim)
 *   D  probe_D  A + the identical prefetch            (prefetch-only control)
 *
 * PREFETCH-DISTANCE SEMANTICS — documented BEFORE any measurement (e-law2x
 * discipline): dependent traversal ⇒ structural lookahead cap is ONE hop.
 * The successor prefetch is issued the moment the next pointer becomes known
 * (head→first-node and node→node transitions).  The arm axis is the
 * equivalence class {off, maximal-successor}.  Bucket-head prefetch at batch
 * init (independent address, computable from the key) is issued in ALL arms
 * and is not an arm axis.
 *
 * SINK GATE (fail-closed, d11-auto4 P3): sink = Σ matched values, hits =
 * match count.  Order-independent.  verify mode checks chain integrity
 * (total keys walked == inserted; every used lane val[j]==key[j]; unused
 * lanes sentinel-filled and unreachable by construction) and cross-arm
 * equality against an independent sequential oracle for EVERY (arm, k).
 * run mode takes the expected sink+hits as argv; every timed rep is checked;
 * any mismatch prints sink_fail and exits 2 (timing discarded downstream).
 *
 * TIMING (x3 protocol addendum): primary metric CPU time
 * (CLOCK_PROCESS_CPUTIME_ID) ns/probe; wall (CLOCK_MONOTONIC) printed per
 * rep for the loadavg-correction question.  Driver records loadavg per
 * launch.  Per-rep circular-rotation variant order (stride coprime with the
 * config count).  Cold = 256 MB scrub before EVERY timed config run.
 *
 * Single core: one thread, no atomics, no OpenMP.  Run under
 * `taskpolicy -c utility` (D8/EV-1 clamp; macOS has no hard pinning).
 *
 * Usage:
 *   e_imv2 verify <32|64> <seed>
 *   e_imv2 run <32|64> <reps_warm> <reps_cold> <expected_sink> <expected_hits> <seed> <k1,k4,...>
 * Output: '#' header lines, then one CSV line per timed config run:
 *   rep,<phase>,<r>,<arm>,<k>,<ns_per_probe_cpu>,<ns_per_probe_wall>,<sink>,<hits>
 * Exit codes: 0 ok, 1 verify fail, 2 sink mismatch, 3 bad args.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <arm_neon.h>

#define SENTINEL 0xFFFFFFFFu
#define MAXK     16
#define SCRUB_SZ (256u << 20)

typedef struct { unsigned long long sink, hits; } res_t;

typedef struct __attribute__((aligned(64))) node4 {
    uint32_t key[4];
    uint32_t val[4];
    struct node4 *next;
} node4_t;

/* ---- splitmix64 (different family from e-imv's xorshift64*; campaign seed) */
static unsigned long long sm_state;
static unsigned long long sm64(void) {
    unsigned long long z = (sm_state += 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

/* murmur3 finalizer on 64 bits; bucket = top 32 bits masked */
static inline uint32_t hash_key(uint32_t x) {
    unsigned long long z = x;
    z = (z ^ (z >> 33)) * 0xff51afd7ed558ccdULL;
    z = (z ^ (z >> 33)) * 0xc4ceb9fe1a85ec53ULL;
    z ^= (z >> 33);
    return (uint32_t)(z >> 32);
}

/* ---- table state (runtime-sized) */
static uint32_t  nkeys, nprobe, nhit, nbucket, bmask, nnodes;
static uint32_t *keys = 0;      /* inserted keys, unsorted */
static node4_t **heads = 0;     /* bucket headers */
static node4_t  *pool = 0;      /* node pool, 64B-aligned, shuffled placement */
static uint32_t *probes = 0;    /* probe stream, shuffled */
static char     *scrub = 0;

static double cpu_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}
static double wall_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

static void die(const char *m) { fprintf(stderr, "FATAL: %s\n", m); exit(1); }

static void init_table(int size_mb, unsigned long long seed) {
    sm_state = seed;
    if (size_mb == 32)      { nkeys = 1u << 21; nprobe = 1u << 21; }
    else if (size_mb == 64) { nkeys = 1u << 22; nprobe = 1u << 21; }
    else die("size must be 32 or 64");
    nbucket = nkeys >> 4;           /* avg 16 keys/bucket = 4 four-key nodes */
    bmask   = nbucket - 1;
    nhit    = nprobe >> 2;          /* 25% hit design */
    if ((nbucket & (nbucket - 1)) != 0) die("nbucket not pow2");

    keys = (uint32_t *)malloc((size_t)nkeys * 4);
    probes = (uint32_t *)malloc((size_t)nprobe * 4);
    heads = (node4_t **)malloc((size_t)nbucket * sizeof(node4_t *));
    if (!keys || !probes || !heads) die("alloc");
    scrub = (char *)malloc(SCRUB_SZ);
    if (!scrub) die("alloc scrub");

    /* inserted keys: random u32, reject sentinel (unused-lane fill value) */
    for (uint32_t i = 0; i < nkeys; i++) {
        uint32_t kk;
        do { kk = (uint32_t)sm64(); } while (kk == SENTINEL);
        keys[i] = kk;
    }

    /* bucket counts, counting-sort keys by bucket (stable not required) */
    uint32_t *cnt = (uint32_t *)calloc(nbucket, 4);
    uint32_t *start = (uint32_t *)malloc(((size_t)nbucket + 1) * 4);
    uint32_t *sorted = (uint32_t *)malloc((size_t)nkeys * 4);
    uint32_t *headidx = (uint32_t *)malloc((size_t)nbucket * 4);
    if (!cnt || !start || !sorted || !headidx) die("alloc build");
    for (uint32_t i = 0; i < nkeys; i++) cnt[hash_key(keys[i]) & bmask]++;
    unsigned long long acc = 0;
    for (uint32_t b = 0; b < nbucket; b++) { start[b] = (uint32_t)acc; acc += cnt[b]; }
    {
        uint32_t *cur = (uint32_t *)malloc((size_t)nbucket * 4);
        if (!cur) die("alloc build");
        memcpy(cur, start, (size_t)nbucket * 4);
        for (uint32_t i = 0; i < nkeys; i++) {
            uint32_t b = hash_key(keys[i]) & bmask;
            sorted[cur[b]++] = keys[i];
        }
        free(cur);
    }

    /* node requirement and pool allocation (64 B aligned, 1 line per node) */
    unsigned long long ntot = 0;
    for (uint32_t b = 0; b < nbucket; b++) ntot += ((unsigned long long)cnt[b] + 3) >> 2;
    nnodes = (uint32_t)ntot;
    pool = (node4_t *)aligned_alloc(64, (size_t)nnodes * sizeof(node4_t));
    if (!pool) die("alloc pool");

    /* fill nodes bucket-major (contiguous per chain in pool order for now) */
    uint32_t cursor = 0;
    for (uint32_t b = 0; b < nbucket; b++) {
        uint32_t c = cnt[b];
        if (c == 0) { headidx[b] = SENTINEL; continue; }
        headidx[b] = cursor;
        uint32_t nn = (c + 3) >> 2;
        const uint32_t *kp = sorted + start[b];
        for (uint32_t m = 0; m < nn; m++) {
            node4_t *nd = &pool[cursor + m];
            for (int j = 0; j < 4; j++) {
                uint32_t idx = m * 4 + (uint32_t)j;
                if (idx < c) { nd->key[j] = kp[idx]; nd->val[j] = kp[idx]; }
                else         { nd->key[j] = SENTINEL; nd->val[j] = 0; }
            }
            nd->next = (m + 1 < nn) ? &pool[cursor + m + 1] : (node4_t *)0;
        }
        cursor += nn;
    }
    if (cursor != nnodes) die("node count mismatch");

    /* scatter the pool: chains must NOT be contiguous in memory, or the
     * hardware stream prefetcher would cover the `next` hops and the
     * dependent-address character would be destroyed by layout. */
    uint32_t *pm = (uint32_t *)malloc((size_t)nnodes * 4);
    node4_t *pool2 = (node4_t *)aligned_alloc(64, (size_t)nnodes * sizeof(node4_t));
    if (!pm || !pool2) die("alloc shuffle");
    for (uint32_t i = 0; i < nnodes; i++) pm[i] = i;
    for (uint32_t i = nnodes - 1; i > 0; i--) {          /* Fisher-Yates */
        uint32_t j = (uint32_t)(sm64() % ((unsigned long long)i + 1));
        uint32_t t = pm[i]; pm[i] = pm[j]; pm[j] = t;
    }
    for (uint32_t i = 0; i < nnodes; i++) pool2[pm[i]] = pool[i];
    for (uint32_t i = 0; i < nnodes; i++) {              /* rewrite next */
        node4_t *nd = &pool2[pm[i]];
        nd->next = nd->next ? &pool2[pm[(uint32_t)(nd->next - pool)]] : (node4_t *)0;
    }
    for (uint32_t b = 0; b < nbucket; b++)
        heads[b] = (headidx[b] == SENTINEL) ? 0 : &pool2[pm[headidx[b]]];
    free(pool); pool = pool2;
    free(pm); free(cnt); free(start); free(sorted); free(headidx);

    /* probe stream: 25% hits from inserted keys, 75% random misses */
    for (uint32_t i = 0; i < nhit; i++) probes[i] = keys[sm64() % nkeys];
    for (uint32_t i = nhit; i < nprobe; i++) {
        uint32_t kk;
        do { kk = (uint32_t)sm64(); } while (kk == SENTINEL);
        probes[i] = kk;
    }
    for (uint32_t i = nprobe - 1; i > 0; i--) {          /* Fisher-Yates */
        uint32_t j = (uint32_t)(sm64() % ((unsigned long long)i + 1));
        uint32_t t = probes[i]; probes[i] = probes[j]; probes[j] = t;
    }
}

/* ---- independent oracle: sequential single-probe scalar walk, no batching,
 * no prefetch, no SIMD — structurally the slowest, simplest correct path. */
static res_t oracle_probe(void) {
    res_t r = {0, 0};
    for (uint32_t i = 0; i < nprobe; i++) {
        uint32_t key = probes[i];
        node4_t *nd = heads[hash_key(key) & bmask];
        while (nd) {
            int found = 0; uint32_t v = 0;
            for (int j = 0; j < 4; j++)
                if (nd->key[j] == key) { found = 1; v = nd->val[j]; break; }
            if (found) { r.sink += v; r.hits++; break; }
            nd = nd->next;
        }
    }
    return r;
}

/* ---- chain integrity: every used lane val==key, sentinel lanes untouched,
 * total keys walked == inserted, no cycles (step budget per bucket). */
static int verify_chains(void) {
    unsigned long long keys_walked = 0, nodes_walked = 0;
    for (uint32_t b = 0; b < nbucket; b++) {
        node4_t *nd = heads[b];
        long long steps = 0;
        while (nd) {
            if (++steps > 4096) return 1;   /* cycle guard */
            for (int j = 0; j < 4; j++) {
                if (nd->key[j] == SENTINEL) { if (nd->val[j] != 0) return 2; }
                else { if (nd->val[j] != nd->key[j]) return 3; keys_walked++; }
            }
            nodes_walked++; nd = nd->next;
        }
    }
    if (keys_walked != (unsigned long long)nkeys) return 4;
    if (nodes_walked != (unsigned long long)nnodes) return 5;
    return 0;
}

/* ---- the four arm kernels, generated from ONE macro so the bodies are
 * structurally identical; any two arms differ ONLY in the compile-time
 * compare mechanism and the prefetch instruction.  Each is its own noinline
 * function so per-arm codegen is independently inspectable (e-law2x §3
 * discipline: any composition number is reported with the disassembly). */
#define DEFINE_PROBE(FN, ARM_SIMD, ARM_PF)                                     \
__attribute__((noinline))                                                      \
static res_t FN(int k, const uint32_t *restrict probes)                        \
{                                                                              \
    uint64_t sink = 0, hits = 0;                                               \
    node4_t *cur[MAXK];                                                        \
    node4_t  nbuf[MAXK];                                                       \
    node4_t *hbuf[MAXK];                                                       \
    uint32_t hh[MAXK], pk[MAXK];                                               \
    uint8_t  st[MAXK];      /* 0 need head, 1 need node, 2 done */             \
    for (uint32_t base = 0; base < nprobe; base += (uint32_t)k) {              \
        int kk = (nprobe - base < (uint32_t)k) ? (int)(nprobe - base) : k;     \
        int nact = kk;                                                         \
        for (int i = 0; i < kk; i++) {                                         \
            uint32_t key = probes[base + i];                                   \
            pk[i] = key;                                                       \
            hh[i] = hash_key(key) & bmask;                                     \
            st[i] = 0;                                                         \
            __builtin_prefetch(&heads[hh[i]], 0, 3);  /* all arms */           \
        }                                                                      \
        while (nact) {                                                         \
            /* stage: issue every pending dependent load (issue-then-use) */   \
            for (int i = 0; i < kk; i++) {                                     \
                if (st[i] == 0)      hbuf[i] = heads[hh[i]];                   \
                else if (st[i] == 1) nbuf[i] = *cur[i];                        \
            }                                                                  \
            /* use */                                                          \
            for (int i = 0; i < kk; i++) {                                     \
                if (st[i] == 0) {                                              \
                    cur[i] = hbuf[i];                                          \
                    if (!cur[i]) { st[i] = 2; nact--; }                        \
                    else {                                                     \
                        st[i] = 1;                                             \
                        if (ARM_PF) __builtin_prefetch(cur[i], 0, 3);          \
                    }                                                          \
                } else if (st[i] == 1) {                                       \
                    const node4_t *nd = &nbuf[i];                              \
                    int found;                                                 \
                    if (ARM_SIMD) {                                            \
                        uint32x4_t vk = vld1q_u32(nd->key);                    \
                        uint32x4_t vq = vdupq_n_u32(pk[i]);                    \
                        uint32x4_t eq = vceqq_u32(vk, vq);                     \
                        found = (vmaxvq_u32(eq) != 0);                         \
                    } else {                                                   \
                        found = (nd->key[0] == pk[i]) | (nd->key[1] == pk[i])  \
                              | (nd->key[2] == pk[i]) | (nd->key[3] == pk[i]); \
                    }                                                          \
                    if (found) {                                               \
                        uint32_t v = 0;                                        \
                        for (int j = 0; j < 4; j++)                            \
                            if (nd->key[j] == pk[i]) v = nd->val[j];           \
                        sink += v; hits++;                                     \
                        st[i] = 2; nact--;                                     \
                    } else {                                                   \
                        node4_t *nx = nd->next;                                \
                        if (!nx) { st[i] = 2; nact--; }                        \
                        else {                                                 \
                            cur[i] = nx;                                       \
                            if (ARM_PF) __builtin_prefetch(nx, 0, 3);          \
                        }                                                      \
                    }                                                          \
                }                                                              \
            }                                                                  \
        }                                                                      \
    }                                                                          \
    { res_t r; r.sink = sink; r.hits = hits; return r; }                       \
}

DEFINE_PROBE(probe_A, 0, 0)   /* scalar,  no prefetch            (baseline) */
DEFINE_PROBE(probe_B, 1, 0)   /* NEON 4-key CMEQ, no prefetch   (SIMD)     */
DEFINE_PROBE(probe_C, 1, 1)   /* B + successor-node prefetch    (IMV)      */
DEFINE_PROBE(probe_D, 0, 1)   /* A + successor-node prefetch    (control)  */

typedef res_t (*probe_fn)(int, const uint32_t *);
static const probe_fn ARM_FN[4] = { probe_A, probe_B, probe_C, probe_D };
static const char ARM_NAME[4] = { 'A', 'B', 'C', 'D' };

static void scrub_cache(void) { memset(scrub, 0xAA, SCRUB_SZ); }

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr,
            "usage: e_imv2 verify <32|64> <seed>\n"
            "       e_imv2 run <32|64> <reps_warm> <reps_cold> <expected_sink>"
            " <expected_hits> <seed> <k1[,k4,...]>\n");
        return 3;
    }

    if (strcmp(argv[1], "verify") == 0) {
        if (argc != 4) { fprintf(stderr, "verify needs: size seed\n"); return 3; }
        int size = atoi(argv[2]);
        unsigned long long seed = strtoull(argv[3], 0, 10);
        init_table(size, seed);
        int rc = verify_chains();
        printf("# e_imv2 verify size=%d nkeys=%u nbucket=%u nnodes=%u nprobe=%u seed=%llu\n",
               size, nkeys, nbucket, nnodes, nprobe, seed);
        printf("chain_integrity=%s\n", rc == 0 ? "PASS" : "FAIL");
        if (rc) { printf("VERIFY FAIL rc=%d\n", rc); return 1; }
        res_t ref = oracle_probe();
        printf("oracle sink=%llu hits=%llu hit_rate=%.4f\n",
               ref.sink, ref.hits, (double)ref.hits / nprobe);
        if (ref.hits + 5000 < nhit || ref.hits > nhit + 5000) {
            printf("hit_band FAIL (design %u)\n", nhit);
            return 1;
        }
        int fails = 0;
        const int KSG[] = { 1, 4, 8, 16 };
        for (int ik = 0; ik < 4; ik++) {
            for (int arm = 0; arm < 4; arm++) {
                res_t r = ARM_FN[arm](KSG[ik], probes);
                int ok = (r.sink == ref.sink && r.hits == ref.hits);
                printf("check arm=%c k=%d sink=%llu hits=%llu %s\n",
                       ARM_NAME[arm], KSG[ik], r.sink, r.hits, ok ? "OK" : "MISMATCH");
                if (!ok) fails++;
            }
        }
        printf("%s expected_sink=%llu expected_hits=%llu\n",
               fails ? "VERIFY FAIL" : "VERIFY PASS", ref.sink, ref.hits);
        return fails ? 1 : 0;
    }

    if (strcmp(argv[1], "run") == 0) {
        if (argc != 9) {
            fprintf(stderr, "run needs: size reps_warm reps_cold expected_sink"
                            " expected_hits seed ks\n");
            return 3;
        }
        int size = atoi(argv[2]);
        int rw = atoi(argv[3]), rc_ = atoi(argv[4]);
        unsigned long long exp_sink = strtoull(argv[5], 0, 10);
        unsigned long long exp_hits = strtoull(argv[6], 0, 10);
        unsigned long long seed = strtoull(argv[7], 0, 10);
        int ks[MAXK], nks = 0;
        char *tok = strtok(argv[8], ",");
        while (tok && nks < MAXK) { ks[nks++] = atoi(tok); tok = strtok(0, ","); }
        if (rw < 1 || rc_ < 1 || nks < 1) { fprintf(stderr, "bad args\n"); return 3; }

        init_table(size, seed);
        int rc = verify_chains();
        if (rc) { fprintf(stderr, "chain integrity FAIL rc=%d\n", rc); return 1; }

        int ncfg = nks * 4;
        int cfg_arm[64], cfg_k[64], n = 0;
        for (int ki = 0; ki < nks; ki++)
            for (int arm = 0; arm < 4; arm++) { cfg_arm[n] = arm; cfg_k[n] = ks[ki]; n++; }

        printf("# e_imv2 run size=%d rw=%d rc=%d ncfg=%d seed=%llu expected_sink=%llu expected_hits=%llu\n",
               size, rw, rc_, ncfg, seed, exp_sink, exp_hits);

        int stride = 5;                       /* coprime with 16-cfg grid */
        while (ncfg % stride == 0) stride = (stride == 5) ? 3 : stride + 2;

        /* Per-rep order: circular rotation by r*stride, PLUS reversal on odd
         * reps.  Rotation alone keeps the fixed within-k arm order (A,B,C,D),
         * so C always runs one position after B (D after A) and any monotone
         * within-rep trend (co-tenant load decay) biases every paired ratio
         * of a later config toward "faster".  Odd-rep reversal flips that
         * bias sign so it cancels in the pooled geomean.  (Pass 1 of this
         * experiment ran rotation-only; its within-block order bias was
         * caught by comparing paired geomeans against ratios-of-medians —
         * up to ~8% on C/B, larger than the 5% verdict bar — and is retained
         * as phase7/raw/e_imv2_runs*_v1_orderartifact.csv.) */
        #define CFG_ORDER(r, j) \
            ((( (r) % 2 == 0 ? (j) : (ncfg - 1 - (j)) ) + ((r) * stride) % ncfg) % ncfg)

        /* warm phase: 2 untimed passes, then rw timed reps (rotated order) */
        for (int w = 0; w < 2; w++)
            for (int c = 0; c < ncfg; c++) ARM_FN[cfg_arm[c]](cfg_k[c], probes);
        for (int r = 0; r < rw; r++) {
            for (int j = 0; j < ncfg; j++) {
                int c = CFG_ORDER(r, j);
                double c0 = cpu_ns(), w0 = wall_ns();
                res_t res = ARM_FN[cfg_arm[c]](cfg_k[c], probes);
                double w1 = wall_ns(), c1 = cpu_ns();
                printf("rep,warm,%d,%c,%d,%.3f,%.3f,%llu,%llu\n",
                       r, ARM_NAME[cfg_arm[c]], cfg_k[c],
                       (c1 - c0) / nprobe, (w1 - w0) / nprobe, res.sink, res.hits);
                if (res.sink != exp_sink || res.hits != exp_hits) {
                    fprintf(stderr, "SINK MISMATCH warm r=%d arm=%c k=%d got=%llu/%llu"
                            " want=%llu/%llu\n", r, ARM_NAME[cfg_arm[c]], cfg_k[c],
                            res.sink, res.hits, exp_sink, exp_hits);
                    printf("sink_fail\n");
                    return 2;
                }
            }
        }

        /* cold phase: 256 MB scrub before EVERY timed config run */
        for (int r = 0; r < rc_; r++) {
            for (int j = 0; j < ncfg; j++) {
                int c = CFG_ORDER(r, j);
                scrub_cache();
                double c0 = cpu_ns(), w0 = wall_ns();
                res_t res = ARM_FN[cfg_arm[c]](cfg_k[c], probes);
                double w1 = wall_ns(), c1 = cpu_ns();
                printf("rep,cold,%d,%c,%d,%.3f,%.3f,%llu,%llu\n",
                       r, ARM_NAME[cfg_arm[c]], cfg_k[c],
                       (c1 - c0) / nprobe, (w1 - w0) / nprobe, res.sink, res.hits);
                if (res.sink != exp_sink || res.hits != exp_hits) {
                    fprintf(stderr, "SINK MISMATCH cold r=%d arm=%c k=%d got=%llu/%llu"
                            " want=%llu/%llu\n", r, ARM_NAME[cfg_arm[c]], cfg_k[c],
                            res.sink, res.hits, exp_sink, exp_hits);
                    printf("sink_fail\n");
                    return 2;
                }
            }
        }
        printf("sink_ok warm=%d cold=%d\n", rw, rc_);
        return 0;
    }

    fprintf(stderr, "unknown mode '%s'\n", argv[1]);
    return 3;
}
