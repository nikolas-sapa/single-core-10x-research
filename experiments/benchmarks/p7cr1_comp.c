// P7-C-R1 (Phase 7 composition lane): the radix-PARTITION marginal ON the
// hash-join class — the one unmeasured dependency link in the composed-program
// design (phase7/reports/P7-C-R1.md). Derived from c4_comp.c (same seed, same
// data build, same sink discipline, same protocol).
//
// Question: radix-partitioning build+probe sides (per-partition L2-resident
// sub-tables, single-threaded radix-join shape) — what marginal does it add
// ON a hash-join probe workload, on top of (E vs A) the fair open-addressing
// baseline?  And algebra (amendment 1 of the prereg): a partitioned dense-
// domain direct index IS the flat direct index (pp*PCAP + (k & (PCAP-1)) == k),
// so radix adds nothing on top of S7 deletion — settled by identity, arm F
// not built.
//
// Arms (one program, one data build, identical logical work per arm):
//   A : fair OA linear-probe baseline, scalar (c4 arm A, unchanged)
//   C : PH direct-index probe deletion (c4 arm C, unchanged)
//   E : radix-partitioned OA: build side AND probe side partitioned into
//       2^PART_BITS partitions by the TOP PART_BITS of oa_hash(k); each
//       partition owns a contiguous slice of CAP = DOM/2^PART_BITS slots
//       (LF 0.5 per partition); probe loop scans probe partition pp
//       sequentially and linear-probes only inside partition pp's slice.
//
// Timed regions: (1) probe-loop time (primary for all marginals); arms E
// additionally time the probe-side partition pass separately; episode total
// = partition pass + probe loop. Build-side partitioning untimed (c1/c2/c4
// build convention), cost recorded to stderr.
//
// Verification standard (fail-closed, c4 discipline): value-sum AND hit-count
// identical across all 3 arms on every rep; hits gate hits == NPROBE/4;
// sentinel-safety build gates.
//
// Protocol: taskpolicy -c utility; CPU time (getrusage) PRIMARY; wall + 1-min
// loadavg per rep; warm = resident; cold = 256 MB scrub before every timed
// cold rep; arm order rotated per rep; n = 7 reps; ONE session (T1, flagged).
//
// Single-core purity: one thread, no OpenMP, no atomics.
//
// Build: cc -O2 -arch arm64 -o p7cr1_comp p7cr1_comp.c
// Run:   taskpolicy -c utility ./p7cr1_comp [dram] > runs.csv  (stderr: sinks)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#include <math.h>

#ifdef __APPLE__
#include <pthread.h>
#endif

static unsigned POOL_BITS = 21;        // build-side entries = 2^POOL_BITS
static unsigned DOM_BITS;              // dense-domain bits = POOL_BITS + 1
static unsigned PART_BITS;             // partitions = 2^PART_BITS (fixed per prereg)
static unsigned long long NPROBE = (1ULL << 21);

static unsigned POOL, DOM, NPART, DOMMASK, PCAP;  // PCAP = slots per partition
#define KVAL(x) ((x) ^ 0x9E3779B9u)
#define SENT   0xFFFFFFFFu
#define HITRAT 4

static unsigned long long rs = 88172645463325252ULL; /* SATTOLO-lineage seed */
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static double wall(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }
static double cpu_ms(void) {
    struct rusage ru; getrusage(RUSAGE_SELF, &ru);
    return (ru.ru_utime.tv_sec + ru.ru_stime.tv_sec) * 1e3
         + (ru.ru_utime.tv_usec + ru.ru_stime.tv_usec) / 1e3;
}
static double load1(void) { double a[3]; if (getloadavg(a, 3) < 1) return -1.0; return a[0]; }

static inline unsigned oa_hash(unsigned k) { return (KVAL(k) * 2654435761u) >> (32 - DOM_BITS); }

// ---- data: identical build for every arm ----------------------------------
static unsigned *skey, *sval;          // A: flat OA table (slots = DOM)
static unsigned *eskey, *esval;        // E: same table, radix-partitioned placement
static unsigned *ph;                   // C: perfect direct index, size DOM
static unsigned *probes, *inskeys;
static unsigned char *dommark;

// E build-side structures (untimed): per-partition contiguous probe buffers
static unsigned *pbuf;                 // NPROBE, partitioned contiguous
static unsigned long long *poff;       // NPART+1 offsets
static double t_ebuild;

static void build_data(void) {
    DOM = 1u << DOM_BITS; DOMMASK = DOM - 1u;
    POOL = 1u << POOL_BITS;
    NPART = 1u << PART_BITS;
    PCAP = DOM >> PART_BITS;
    inskeys = malloc(4u * POOL);
    probes  = malloc(4u * NPROBE);
    dommark = calloc(DOM, 1);
    unsigned *dom = malloc(4u * DOM);
    for (unsigned i = 0; i < DOM; i++) dom[i] = i;
    for (unsigned i = 0; i < POOL; i++) {              // partial FY selection shuffle
        unsigned j = i + (unsigned)(xs() % (DOM - i));
        unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
    }
    for (unsigned i = 0; i < POOL; i++) { inskeys[i] = dom[i]; dommark[dom[i]] = 1; }
    free(dom);
    for (unsigned i = 0; i < POOL; i++) {
        if (KVAL(inskeys[i]) == 0u || KVAL(inskeys[i]) == SENT) {
            fprintf(stderr, "BUILD ABORT: key %u collides with slot/sentinel encoding\n", inskeys[i]);
            exit(3);
        }
    }
    // A: flat OA table, LF 0.5 (c4 arm A, unchanged)
    skey = malloc(4u * DOM); sval = malloc(4u * DOM);
    double t0 = wall();
    for (unsigned i = 0; i < DOM; i++) skey[i] = 0u;
    for (unsigned i = 0; i < POOL; i++) {
        unsigned k = inskeys[i], kk = KVAL(k), v = kk;
        unsigned j = oa_hash(k);
        while (skey[j] != 0u) j = (j + 1) & DOMMASK;
        skey[j] = kk; sval[j] = v;
    }
    // E: radix-partitioned OA — partition digit = top PART_BITS of oa_hash(k);
    // partition pp owns slots [pp*PCAP, (pp+1)*PCAP); local hash = low bits.
    eskey = malloc(4u * DOM); esval = malloc(4u * DOM);
    for (unsigned i = 0; i < DOM; i++) eskey[i] = 0u;
    for (unsigned i = 0; i < POOL; i++) {
        unsigned k = inskeys[i], kk = KVAL(k), v = kk, h = oa_hash(k);
        unsigned pp = h >> (DOM_BITS - PART_BITS);
        unsigned j = (pp << (DOM_BITS - PART_BITS)) | (h & (PCAP - 1));
        unsigned lm = PCAP - 1, base = pp << (DOM_BITS - PART_BITS);
        while (eskey[j] != 0u) { j = base + ((j - base + 1) & lm); }
        eskey[j] = kk; esval[j] = v;
    }
    t_ebuild = (wall() - t0) / 1e6;
    // probe stream: exact 25% hits, misses in-domain not-present (identical to c4)
    for (unsigned long long i = 0; i < NPROBE; i++) {
        if (i % HITRAT == 0) probes[i] = inskeys[xs() & (POOL - 1)];
        else { unsigned k; do { k = xs() & DOMMASK; } while (dommark[k]); probes[i] = k; }
    }
}

static void ph_build(void) {
    ph = malloc(4u * DOM);
    memset(ph, 0xFF, 4u * DOM);
    double t0 = wall();
    for (unsigned i = 0; i < POOL; i++) ph[inskeys[i]] = KVAL(inskeys[i]);
    fprintf(stderr, "build cost ms (untimed): OA+E-tables %.1f | PH %.1f\n",
            t_ebuild, (wall() - t0) / 1e6);
}

// ---- A: fair baseline (c4 arm A, unchanged) --------------------------------
static unsigned long long hj_oa(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned k = p[i], kk = KVAL(k), j = oa_hash(k);
        while (1) {
            unsigned sk = skey[j];
            if (sk == kk) { s += sval[j]; (*hits)++; break; }
            if (sk == 0u) break;
            j = (j + 1) & DOMMASK;
        }
    }
    return s;
}

// ---- C: PH direct index (c4 arm C, unchanged) ------------------------------
static unsigned long long hj_ph(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned v = p[i]; v = ph[v];
        if (v != SENT) { s += v; (*hits)++; }
    }
    return s;
}

// ---- E: probe-side partition pass (timed separately) -----------------------
static void partition_probes(void) {
    unsigned *cnt = calloc(NPART + 1, sizeof *cnt);
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned h = oa_hash(probes[i]);
        cnt[h >> (DOM_BITS - PART_BITS)]++;
    }
    poff[0] = 0;
    for (unsigned pp = 0; pp < NPART; pp++) poff[pp + 1] = poff[pp] + cnt[pp];
    for (unsigned pp = 0; pp < NPART; pp++) cnt[pp] = (unsigned)poff[pp];
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned h = oa_hash(probes[i]);
        unsigned pp = h >> (DOM_BITS - PART_BITS);
        pbuf[cnt[pp]++] = probes[i];
    }
    free(cnt);
}

// ---- E: radix-partitioned OA probe -----------------------------------------
static unsigned long long hj_radix_oa(const unsigned *p, unsigned *hits) {
    (void)p;                                   // consumes pbuf/poff
    unsigned long long s = 0; unsigned h = 0;
    unsigned lm = PCAP - 1;
    for (unsigned pp = 0; pp < NPART; pp++) {
        unsigned base = pp << (DOM_BITS - PART_BITS);
        unsigned long long end = poff[pp + 1];
        for (unsigned long long i = poff[pp]; i < end; i++) {
            unsigned k = pbuf[i], kk = KVAL(k), jh = oa_hash(k);
            unsigned j = base | (jh & lm);
            while (1) {
                unsigned sk = eskey[j];
                if (sk == kk) { s += esval[j]; h++; break; }
                if (sk == 0u) break;
                j = base + ((j - base + 1) & lm);
            }
        }
    }
    *hits = h;
    return s;
}

// ---------------- harness ----------------
#define SCRUB_BYTES (256u << 20)
static unsigned long long *scrub;
static void scrub_cache(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < SCRUB_BYTES / 8; i += 8) s += scrub[i];
    volatile unsigned long long keep = s; (void)keep;
}

#define NARM 3
typedef unsigned long long (*hj_fn)(const unsigned *, unsigned *);


int main(int argc, char **argv) {
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 clamp */
#endif
    int dram = (argc > 1 && strcmp(argv[1], "dram") == 0);
    if (dram) { POOL_BITS = 25; NPROBE = (1ULL << 20); }
    DOM_BITS = POOL_BITS + 1;
    PART_BITS = dram ? 7 : 3;          // fixed per prereg: per-partition SoA <= 2 MB

    scrub = malloc(SCRUB_BYTES);
    memset(scrub, 1, SCRUB_BYTES);

    build_data();
    pbuf = malloc(4u * NPROBE);
    poff = malloc(((size_t)NPART + 1) * sizeof *poff); poff[0] = 0;
    ph_build();
    fprintf(stderr, "config: build side %u keys (%.0f MB SoA), domain 2^%u (PH %.0f MB), "
            "partitions 2^%u (per-partition OA slice %.1f MB, PH slice %.1f MB), probes %llu, %s\n",
            POOL, 8.0 * POOL / 1048576.0, DOM_BITS, 4.0 * DOM / 1048576.0, PART_BITS,
            8.0 * PCAP / 1048576.0, 4.0 * PCAP / 1048576.0, NPROBE,
            dram ? "DRAM control" : "primary 32MB");

    hj_fn fns[NARM] = { hj_oa, hj_ph, hj_radix_oa };
    const char *names[NARM] = { "A_oa_scalar", "C_ph_direct", "E_radix_part_oa" };

    // sink verification: all arms, identical data -> identical sum AND hits
    unsigned long long sums[NARM]; unsigned hv[NARM];
    { unsigned h = 0; sums[0] = hj_oa(probes, &h); hv[0] = h; }
    { unsigned h = 0; sums[1] = hj_ph(probes, &h); hv[1] = h; }
    { unsigned h = 0; partition_probes(); sums[2] = hj_radix_oa(probes, &h); hv[2] = h; }
    for (int v = 1; v < NARM; v++) {
        if (sums[v] != sums[0] || hv[v] != hv[0]) {
            fprintf(stderr, "SINK MISMATCH arm %d (%s): sum %llu vs %llu, hits %u vs %u\n",
                    v, names[v], sums[v], sums[0], hv[v], hv[0]);
            return 1;
        }
    }
    if (hv[0] != NPROBE / 4) {
        fprintf(stderr, "DEGENERATE WORKLOAD: hits %u != %llu\n", hv[0], NPROBE / 4);
        return 1;
    }
    fprintf(stderr, "SINKS OK sum=%llu hits=%u/%llu (all %d arms identical)\n",
            sums[0], hv[0], NPROBE, NARM);

    // warm-up (untimed)
    { unsigned h; for (int v = 0; v < NARM; v++) { h = 0; fns[v](probes, &h); } }

    printf("# p7cr1_comp: radix-partition marginal ON hash-join class; single thread; taskpolicy -c utility\n");
    printf("# CPU time PRIMARY; wall and loadavg recorded per rep\n");
    printf("arm,cache,rep,cpu_ms,wall_ms,load1\n");
    int reps = 7;
    for (int r = 0; r < reps; r++) {
        for (int v = 0; v < NARM; v++) {              // warm pass, rotated order (D8)
            int a = (v + r) % NARM;
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s warm rep %d\n", names[a], r); return 1; }
            printf("%s,warm,%d,%.3f,%.3f,%.2f\n", names[a], r, c1 - c0, (w1 - w0) / 1e6, load1());
        }
        {   // E warm episode: partition pass + probe loop, one timed region
            double c0 = cpu_ms(), w0 = wall();
            partition_probes();
            double cm = cpu_ms() - c0, wm = wall() - w0;
            printf("E_partpass,warm,%d,%.3f,%.3f,%.2f\n", r, cm, wm / 1e6, load1());
            double c1 = cpu_ms(), w1 = wall();
            unsigned h = 0; unsigned long long s = hj_radix_oa(probes, &h);
            double c2 = cpu_ms(), w2 = wall();
            if (s != sums[2] || h != hv[2]) { fprintf(stderr, "SINK DRIFT E warm episode rep %d\n", r); return 1; }
            printf("E_radix_ep,warm,%d,%.3f,%.3f,%.2f\n", r, c2 - c1, (w2 - w1) / 1e6, load1());
            printf("E_episode,warm,%d,%.3f,%.3f,%.2f\n", r, c2 - c0, (w2 - w0) / 1e6, load1());
        }
        for (int v = 0; v < NARM; v++) {              // cold pass: 256MB scrub before every timed cold rep
            int a = (v + r) % NARM;
            scrub_cache();
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s cold rep %d\n", names[a], r); return 1; }
            printf("%s,cold,%d,%.3f,%.3f,%.2f\n", names[a], r, c1 - c0, (w1 - w0) / 1e6, load1());
        }
        {   // E cold: scrub, then partition pass + probe loop as one episode AND separately
            scrub_cache();
            double c0 = cpu_ms(), w0 = wall();
            partition_probes();
            double cm = cpu_ms() - c0, wm = wall() - w0;
            printf("E_partpass,cold,%d,%.3f,%.3f,%.2f\n", r, cm, wm / 1e6, load1());
            double c1 = cpu_ms(), w1 = wall();
            unsigned h = 0; unsigned long long s = hj_radix_oa(probes, &h);
            double c2 = cpu_ms(), w2 = wall();
            if (s != sums[2] || h != hv[2]) { fprintf(stderr, "SINK DRIFT E cold rep %d\n", r); return 1; }
            printf("E_radix_ep,cold,%d,%.3f,%.3f,%.2f\n", r, c2 - c1, (w2 - w1) / 1e6, load1());
            printf("E_episode,cold,%d,%.3f,%.3f,%.2f\n", r, c2 - c0, (w2 - w0) / 1e6, load1());
        }
        fflush(stdout);
    }

    // statistics (paired ratios, geomean, 95% log-t CI) computed from the CSV by
    // experiments/benchmarks/p7cr1_analyze.py — the C program only emits rows.
    return 0;
}
