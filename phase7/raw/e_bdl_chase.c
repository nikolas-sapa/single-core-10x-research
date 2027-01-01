// e_bdl_chase.c — standalone chase kernel for the BatchedDependentLoad (BDL)
// pass prototype (Phase 7 engineering agent E-BDL).
//
// Shape = the campaign's E2f chained probe (experiments/benchmarks/e2f_layout.c,
// `probe_chain`) minus the key-match branch, so the inner loop body is
// straight-line — the SIMPLE case the prototype pass is allowed to take:
//
//   for (i = 0; i < NPROBES; i++) {          // outer loop O (independent items)
//       int e = head[HASH(p[i])];            // chain start (pure computation)
//       unsigned s = 0;
//       while (e != -1) {                    // inner loop L: x = A[x] recurrence
//           s += val0[e];                    //   payload use (load)
//           e = nxt[e];                      //   load-fed pointer induction
//       }
//       out[i] = s;                          // merge (store, no accumulator phi)
//   }
//
// The load->address recurrence (e = nxt[e]) is what no shipped LLVM pass
// restructures (d5-compiler2 §1 falsifier). The manual campaign transform
// interleaves K independent chains (AMAC-style, e2f's probe_chain_batch).
//
// Four arms, one binary, so the sink check compares identical data structures:
//   arm=naive    : the loop above (pass input shape)
//   arm=manual8  : hand-written batch-8 staging (the manual transform, K=8)
//   arm=manual16 : hand-written batch-16 staging (the campaign's measured form)
// The bdl8 arm is the SAME naive loop with the pass applied to its .ll —
// a separate binary (bench_bdl) built from phase7/raw/e_bdl_chase_bdl.ll.
//
// Protocol (campaign conventions, phase5/x3_pinned_rerun.md + D8/EV-1 clamp):
//   - QoS clamp USER_INTERACTIVE in-process (macOS has no hard pinning —
//     named confound), build untimed, warm cache, sink checked every rep,
//     one rep per process invocation, CSV line "arm,rep,ms" on stdout.
//   - 7 reps, interleaved across arms by the runner script (D8 drift rule).
//
// Single-core purity: one thread, ILP/MLP only.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <pthread.h>

#define NBUCK   (1 << 18)
#define POOL    (1 << 21)
#define NPROBES (1 << 20)

static int head[NBUCK], nxt[POOL];
static unsigned val0[POOL], out[NPROBES];
static unsigned probes_arr[NPROBES];

static unsigned long long rs = 88172645463325252ULL; // campaign xorshift seed
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}
static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

#define HASH(k) (((k) * 2654435761u) & (NBUCK - 1))

// ---- arm 1: naive (the pass's input shape) --------------------------------
__attribute__((noinline))
static void chase_naive(const unsigned *p) {
    for (int i = 0; i < NPROBES; i++) {
        int e = head[HASH(p[i])];
        unsigned s = 0;
        while (e != -1) {
            s += val0[e];
            e = nxt[e];
        }
        out[i] = s;
    }
}

// ---- arm 2: manual batch-8 (hand transform, same code shape the pass emits) -
// ---- arm 3: manual batch-16 (the campaign's measured 1.70x form) -----------
__attribute__((noinline))
static void chase_manual(const unsigned *p, int K) {
    int b = NPROBES / K;
    for (int i = 0; i < b; i++) {
        int ents[16]; unsigned sums[16];
        for (int j = 0; j < K; j++) {
            sums[j] = 0;
            ents[j] = head[HASH(p[i * K + j])];
        }
        int live = K;
        while (live) {
            live = 0;
            for (int j = 0; j < K; j++) {
                int e = ents[j];
                if (e != -1) {
                    sums[j] += val0[e];
                    ents[j] = nxt[e];
                    if (ents[j] != -1) live++;
                }
            }
        }
        for (int j = 0; j < K; j++)
            out[i * K + j] = sums[j];
    }
}

static unsigned long long sink_of_out(void) {
    unsigned long long a = 0;
    for (int i = 0; i < NPROBES; i++) a += out[i];
    return a;
}

int main(int argc, char **argv) {
    if (argc < 3) { fprintf(stderr, "usage: %s arm rep\n", argv[0]); return 2; }
    const char *arm = argv[1];
    int rep = atoi(argv[2]);

    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 clamp */

    // ---- build (untimed): same construction as e2f_layout.c ----
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    for (int i = 0; i < POOL; i++) {
        unsigned k = (unsigned)xs();
        unsigned b = HASH(k);
        val0[i] = 1; nxt[i] = head[b]; head[b] = i;
    }
    for (int i = 0; i < NPROBES; i++)
        probes_arr[i] = (unsigned)xs();

    memset(out, 0, sizeof out);
    double t0 = now();
    if (!strcmp(arm, "naive") || !strcmp(arm, "bdl8"))
        chase_naive(probes_arr); // bdl8 = same function, pass-transformed .ll
    else if (!strcmp(arm, "manual8")) chase_manual(probes_arr, 8);
    else if (!strcmp(arm, "manual16"))chase_manual(probes_arr, 16);
    else { fprintf(stderr, "bad arm %s\n", arm); return 2; }
    double t1 = now();

    unsigned long long sink = sink_of_out();
    fprintf(stderr, "sink=%llu\n", sink);
    printf("%s,%d,%.3f\n", arm, rep, (t1 - t0) / 1e6);
    return 0;
}
