// e_bdlgen_hashjoin.c — E-BDL generalization falsifier, hash-join arm.
// Phase 7. The REAL E2c workload (experiments/benchmarks/hashjoin_variants.c):
// same table (NBUCK=2^18, POOL=2^21, random keys), same probe distribution
// (25% hits), same key-match branch in the probe. The pass's synthetic win
// (1.90x) was measured on this shape MINUS the key-match branch; this
// experiment measures whether the pass (or the manual form) transfers here.
//
// MERGE-FORM ADAPTATION (prereg Amendment 2, before measurement): E2c's
// `s1 += probe(...)` register accumulator creates a second outer-header phi,
// which the pass rejects ("outer header has multiple phis" — found during
// bring-up, before any timing). All arms therefore use the ARRAY-SINK merge
// (out[i] = per-probe result; global sink = order-independent sum over
// out[]) — exactly the synthetic kernel's merge shape. Same values, same
// work (+1 store/probe). The accumulator-form rejection is itself reported
// as a pass limitation.
//
// Arms (one binary, arm selected by argv[1]; bdl arms run the SAME naive
// code from a pass-transformed .ll — separate binaries):
//   naive    : probe inlined into the probe loop = the pass's input shape
//              (inlining is semantics-preserving; -O2 does it anyway)
//   sel      : same walk, key-match branch written as a source-level select
//              (predication-enabler probe; the -O0 IR still branches, so the
//              .ll-level hand-predicated variant is built separately)
//   manual8 / manual16 : the E2c issue-then-use batch form at K
//
// Protocol: QoS clamp EV-1; CPU time primary (CLOCK_PROCESS_CPUTIME_ID),
// wall secondary; one timed rep per process launch; sink printed to stderr.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <pthread.h>

#define NPROBES (1 << 20)
#define NBUCK   (1 << 18)          // 256K buckets -> avg chain ~8
#define POOL    (1 << 21)          // 2M entries

static int head[NBUCK];
static int nxt[POOL];
static unsigned key[POOL];
static unsigned val[POOL];
static unsigned out[NPROBES];
static int used = 0;

static unsigned long long rs = 88172645463325252ULL; // campaign xorshift seed
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}
static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}
static double cpu_now(void) {
    struct timespec ts; clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

#define HASH(k) (((k) * 2654435761u) & (NBUCK - 1))

static void insert_key(unsigned k, unsigned v) {
    unsigned b = HASH(k);
    key[used] = k; val[used] = v; nxt[used] = head[b]; head[b] = used;
    used++;
}

// The REAL probe: key-match branch inside the chain walk (E2c probe_one).
// always_inline so the naive arm is the pass's input shape (nest in one
// function) both at -O0 (for the .ll pass input) and -O2.
__attribute__((always_inline)) static inline
unsigned probe_one(unsigned k) {
    unsigned b = HASH(k);
    unsigned s = 0;
    for (int e = head[b]; e != -1; e = nxt[e])
        if (key[e] == k) { s += val[e]; }
    return s;
}

// ---- naive arm: the pass's input shape (nest in main) ----------------------
__attribute__((noinline)) static void probe_naive(const unsigned *p) {
    for (int i = 0; i < NPROBES; i++)
        out[i] = probe_one(p[i]);
}

// ---- sel arm: IDENTICAL semantics, branch written as a source-level select --
// This is the guard-synthesis (branch-predication) enabler of d5-compiler1
// made concrete at the source level. Same chain walk, same sums.
__attribute__((always_inline)) static inline
unsigned probe_one_sel(unsigned k) {
    unsigned b = HASH(k);
    unsigned s = 0;
    for (int e = head[b]; e != -1; e = nxt[e])
        s += (key[e] == k) ? val[e] : 0;
    return s;
}
__attribute__((noinline)) static void probe_sel(const unsigned *p) {
    for (int i = 0; i < NPROBES; i++)
        out[i] = probe_one_sel(p[i]);
}

// ---- manual batch (E2c issue-then-use form, parameterized K) ---------------
__attribute__((noinline)) static void probe_manual(const unsigned *p, int K) {
    int b = NPROBES / K;
    for (int i = 0; i < b; i++) {
        unsigned sums[16]; int ents[16];
        for (int j = 0; j < K; j++) {
            unsigned k = p[i * K + j];
            ents[j] = head[HASH(k)];
            sums[j] = 0;
        }
        int live = K;
        while (live) {
            live = 0;
            for (int j = 0; j < K; j++) {
                int e = ents[j];
                if (e != -1) {
                    unsigned k2 = p[i * K + j];
                    sums[j] += (key[e] == k2) ? val[e] : 0;
                    ents[j] = nxt[e];
                    if (ents[j] != -1) live++;
                }
            }
        }
        for (int j = 0; j < K; j++) out[i * K + j] = sums[j];
    }
    for (int i = b * K; i < NPROBES; i++) out[i] = probe_one(p[i]); // tail
}

int main(int argc, char **argv) {
    if (argc < 3) { fprintf(stderr, "usage: %s arm rep\n", argv[0]); return 2; }
    const char *arm = argv[1];
    int rep = atoi(argv[2]);

    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 */

    // ---- build (untimed): exactly E2c's construction ----
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    for (int i = 0; i < POOL; i++) insert_key((unsigned)xs(), 1);
    unsigned *probes = malloc(NPROBES * sizeof *probes);
    for (int i = 0; i < NPROBES; i++)
        probes[i] = (i % 4 == 0) ? key[xs() & (POOL - 1)] : (unsigned)xs();

    double c0 = cpu_now(), t0 = now();
    if (!strcmp(arm, "naive")) probe_naive(probes);
    else if (!strcmp(arm, "sel")) probe_sel(probes);
    else if (!strcmp(arm, "manual8"))  probe_manual(probes, 8);
    else if (!strcmp(arm, "manual16")) probe_manual(probes, 16);
    else { fprintf(stderr, "bad arm %s\n", arm); return 2; }
    double c1 = cpu_now(), t1 = now();

    unsigned long long sink = 0;
    for (int i = 0; i < NPROBES; i++) sink += out[i];
    fprintf(stderr, "sink=%llu\n", sink);
    printf("%s,%d,%.3f,%.3f\n", arm, rep, (c1 - c0) / 1e6, (t1 - t0) / 1e6);
    return 0;
}
