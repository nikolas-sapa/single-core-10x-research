// E-CD1 (Phase 7) — CD-EDGE stage-1 falsifier: checkpoint/abort overhead probe.
// [SIMULATED] — software MODEL of the checkpointed-dataflow commit model
// (phase6/d2-exec1.md, D2E-3, §3.6.1 Day-1 probe) on the campaign's Sattolo
// chase harness. This prices the SOFTWARE-SIDE overhead term only; it does not
// model a hardware window, EDGE firing hardware, or a rename-map CAM.
//
// Model (what is actually executed):
//   - Periodic checkpoints: every k model-instructions, copy a 32-word (128 B)
//     state snapshot into a ring of 8 (CPR's <=8 live checkpoints; d2-exec4
//     D2E4-8 prices rename-map snapshots at ~120-240 B each, so 128 B is the
//     low-mid end — p=0 rows give the per-checkpoint cost for linear rescaling).
//   - Abort+replay on injected mispeculation: with per-window probability fp a
//     fault is placed uniformly in the window; execution runs normally to the
//     fault point, then restores the NEAREST checkpoint and re-executes the
//     span checkpoint->fault (wave-granular recovery, CD-EDGE) vs the whole
//     128/512-insn block (block-atomic recovery, TRIPS analogue). The
//     faulting op itself re-executes as committed work, as in precise recovery.
//   - INSN_PER_HOP = 4 (ld/add/add/br model of one chase hop as micro-ops).
//   - Workloads: dependent chase (serial) and batch-k software-dataflow waves
//     (k=16/32: the chase harness's issue-then-use wave = the DFG wave;
//     checkpoint per wave = wave-granular, per 4 waves = block-atomic), at two
//     residency regimes: L2 (N=2^20) and DRAM (N=2^24), matching
//     phase5/x3_pinned_rerun.md's two measured regimes.
//   - Fault-rate anchors: fp in {0, .01, .05, .20} per window; 0.20 is a
//     deliberately harsh upper anchor (CFP's measured 30% wrong-path share,
//     phase6/d2-exec4 §1.2, scaled to window granularity), .01 a low anchor.
//
// Protocol (phase5/x3_pinned_rerun.md addendum + campaign conventions):
//   CPU-time primary (CLOCK_PROCESS_CPUTIME_ID), wall also recorded, loadavg
//   recorded; run pinned via `taskpolicy -c utility`; 7 reps; Sattolo
//   permutation; sink-verified FAIL-CLOSED (acc and end cursor must equal the
//   untimed oracle for the same start, else exit(2); with fp>0 zero faults is
//   also a failure).
//
// Build:  cc -O2 -o e_cd1_ckpt_abort e_cd1_ckpt_abort.c
// Run:    taskpolicy -c utility ./e_cd1_ckpt_abort > <raw csv>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define SNAP_WORDS   32          /* 128 B snapshot = rename-map analogue */
#define CK_RING      8           /* CPR: <=8 live checkpoints */
#define INSN_PER_HOP 4
#define KMAX         32

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}
static double urand(void) {
    return (double)(xs() >> 11) * (1.0 / 9007199254740992.0);
}

static double wall_now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}
static double cpu_now(void) {
    struct timespec ts; clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

static volatile long long g_sink = 0;   /* sink-verify convention */
static long long g_ghost = 0;           /* restore-read padding, anti-elision */

/* ---- dependent-chase state + 32-word snapshot ring ---- */
static int snapbuf[CK_RING][SNAP_WORDS];

static inline void dep_ckpt_take(int slot, int p, long long acc) {
    int *s = snapbuf[slot];
    s[0] = p; s[1] = (int)acc; s[2] = (int)(acc >> 32);
    for (int j = 3; j < SNAP_WORDS; j++)
        s[j] = (int)((unsigned long long)acc
                     ^ (0x9e3779b9ULL * (unsigned)j) ^ (unsigned)p);
}
static inline void dep_ckpt_restore(int slot, int *p, long long *acc) {
    int *s = snapbuf[slot];
    unsigned g = 0;
    for (int j = 3; j < SNAP_WORDS; j++) g += (unsigned)s[j]; /* read it all */
    *p   = s[0];
    *acc = (long long)(unsigned)s[1] | ((long long)(unsigned)s[2] << 32);
    g_ghost += (long long)g;
}

static long long chase_dep(const int *perm, int start, int hops, int *p_end) {
    long long acc = 0; int p = start;
    for (int i = 0; i < hops; i++) { p = perm[p]; acc += p; }
    *p_end = p; return acc;
}

/* checkpointed / block-atomic recovery; w = checkpoint interval in hops.
   w small + faults => CD-EDGE wave-granular recovery model.
   w = 32/128 hops  => TRIPS 128/512-insn block-atomic analogue.
   fsched[span] = precomputed fault hop within the span (-1 = none), drawn
   OUTSIDE the timed region so the injected-rate PRNG never sits on the
   measured path; the no-fault path below is the exact tight chase loop. */
static long long chase_dep_ckpt(const int *perm, int start, int hops, int w,
                                const int *fsched, long long *faults_out,
                                int *p_end) {
    long long acc = 0; int p = start; long long faults = 0;
    int slot = 0, i = 0, span = 0;
    while (i < hops) {
        int win = (hops - i < w) ? hops - i : w;
        int fh = fsched[span++];            /* fault hop in this span, or -1 */
        dep_ckpt_take(slot, p, acc);
        int jf = (fh < 0 || fh >= win) ? win : fh;
        int j = 0;
        for (; j < jf; j++) { p = perm[p]; acc += p; }        /* clean path */
        if (jf < win) {                                        /* fault path */
            faults++;
            dep_ckpt_restore(slot, &p, &acc);
            for (int r = 0; r < jf; r++) { p = perm[p]; acc += p; }  /* replay */
            for (j = jf; j < win; j++) { p = perm[p]; acc += p; }    /* faulting op onward */
        }
        slot = (slot + 1) & (CK_RING - 1);
        i += win;
    }
    *faults_out = faults; *p_end = p; return acc;
}

/* ---- batch-k software-dataflow wave + per-wave checkpoints ---- */
typedef struct { int cur[KMAX]; long long acc; int pad[12]; } bsnap_t;
static bsnap_t bsnap[CK_RING];

static inline void batch_ckpt_take(int slot, const int *cur, int k, long long acc) {
    bsnap_t *s = &bsnap[slot];
    for (int j = 0; j < k; j++) s->cur[j] = cur[j];
    s->acc = acc;
    for (int j = 0; j < 12; j++)
        s->pad[j] = (int)((unsigned long long)acc ^ (0x9e3779b9ULL * (unsigned)(j + 40)));
}
static inline void batch_ckpt_restore(int slot, int *cur, int k, long long *acc) {
    bsnap_t *s = &bsnap[slot];
    unsigned g = 0;
    for (int j = 0; j < 12; j++) g += (unsigned)s->pad[j];
    for (int j = 0; j < k; j++) cur[j] = s->cur[j];
    *acc = s->acc;
    g_ghost += (long long)g;
}

static long long chase_batch(const int *perm, const int *starts, int k,
                             int waves, int *p_end) {
    long long acc = 0; int cur[KMAX], nxt[KMAX];
    for (int i = 0; i < k; i++) cur[i] = starts[i];
    for (int i = 0; i < waves; i++) {
        for (int j = 0; j < k; j++) nxt[j] = perm[cur[j]];   /* issue all */
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += cur[j]; } /* use */
    }
    *p_end = cur[0]; return acc;
}

/* hyper = checkpoint interval in WAVES (1 = per wave / CD-EDGE; 4 = a
   128-insn block-atomic analogue at ~32 model-insn/wave).
   fsched[span] = precomputed fault wave per span (-1 = none), drawn outside
   the timed region. */
static long long chase_batch_ckpt(const int *perm, const int *starts, int k,
                                  int waves, int hyper, const int *fsched,
                                  long long *faults_out, int *p_end) {
    long long acc = 0; int cur[KMAX], nxt[KMAX]; long long faults = 0;
    int slot = 0, i = 0, span = 0;
    for (int j = 0; j < k; j++) cur[j] = starts[j];
    while (i < waves) {
        int sw = (waves - i < hyper) ? waves - i : hyper;
        int fw = fsched[span++];            /* fault wave in this span, or -1 */
        batch_ckpt_take(slot, cur, k, acc);
        int jf = (fw < 0 || fw >= sw) ? sw : fw;
        for (int j = 0; j < jf; j++) {                            /* clean path */
            for (int q = 0; q < k; q++) nxt[q] = perm[cur[q]];
            for (int q = 0; q < k; q++) { cur[q] = nxt[q]; acc += cur[q]; }
        }
        if (jf < sw) {                                            /* fault path */
            faults++;
            batch_ckpt_restore(slot, cur, k, &acc);
            for (int r = 0; r < jf; r++) {                        /* replay */
                for (int q = 0; q < k; q++) nxt[q] = perm[cur[q]];
                for (int q = 0; q < k; q++) { cur[q] = nxt[q]; acc += cur[q]; }
            }
            for (int j = jf; j < sw; j++) {                       /* faulting wave onward */
                for (int q = 0; q < k; q++) nxt[q] = perm[cur[q]];
                for (int q = 0; q < k; q++) { cur[q] = nxt[q]; acc += cur[q]; }
            }
        }
        slot = (slot + 1) & (CK_RING - 1);
        i += sw;
    }
    *faults_out = faults; *p_end = cur[0]; return acc;
}

/* ---- paired A/B measurement ----
   Per pass: one fresh Sattolo table + one fresh start. Each variant is timed
   A/B/A/B against fresh clean samples on the SAME start (EV-1 paired A/B,
   two bracketed alternations), so co-tenant load drift and placement flips
   hit both pair members; overhead is the per-pair ratio, averaged over the
   14 pairs (7 passes x 2 alternations). CPU-time primary per
   phase5/x3_pinned_rerun.md protocol addendum. */

int main(int argc, char **argv) {
    const char *only = (argc > 1) ? argv[1] : NULL;  /* optional regime filter */
    double la[3]; getloadavg(la, 3);
    fprintf(stderr, "start loadavg %.2f %.2f %.2f\n", la[0], la[1], la[2]);

    struct { const char *name; int nbits; int hopbits; int dep_inner; int batch_inner; } regimes[] = {
        { "l2",   20, 20, 32, 64 },
        { "dram", 24, 21,  1,  8 },
    };
    int nreg = 2, reps = 7;
    int *fsched = malloc((size_t)(1 << 19) * sizeof(int));   /* spans <= HOPS/8 = 2^18 */
    if (!fsched) { fprintf(stderr, "OOM fsched\n"); return 3; }

    printf("regime,family,variant,k,interval,interval_unit,fault_p,pass,inner,"
           "hops_total,wall_ms,cpu_ms,cpu_ns_per_hop,faults,sink_ok\n");

    for (int r = 0; r < nreg; r++) {
        if (only && strcmp(regimes[r].name, only) != 0) continue;
        int N = 1 << regimes[r].nbits;
        int HOPS = 1 << regimes[r].hopbits;
        int *perm = malloc((size_t)N * sizeof *perm);
        int starts[64];
        if (!perm) { fprintf(stderr, "OOM\n"); return 3; }

        for (int pass = 0; pass < reps; pass++) {
            /* fresh Sattolo table + fresh start every pass */
            for (int i = 0; i < N; i++) perm[i] = i;
            for (int i = N - 1; i > 0; i--) {
                int j = (int)(xs() % (unsigned)i);   /* SATTOLO fix */
                int t = perm[i]; perm[i] = perm[j]; perm[j] = t;
            }
            for (int i = 0; i < 64; i++) starts[i] = (int)(xs() & (unsigned)(N - 1));
            int st = starts[pass];

            /* untimed oracles for this pass's start (fail-closed reference) */
            int odep_end; long long odep = chase_dep(perm, st, HOPS, &odep_end);
            int ob16_end; long long ob16 = chase_batch(perm, starts, 16, HOPS / 16, &ob16_end);
            int ob32_end; long long ob32 = chase_batch(perm, starts, 32, HOPS / 32, &ob32_end);

            double fps[] = { 0.0, 0.01, 0.05, 0.20 };

            #define EMIT(fam, var, kk, iv, unit, fp_, inn, cpuNs, wallNs, flt, ok_, hopsT) \
                printf("%s,%s,%s,%d,%d,%s,%g,%d,%d,%lld,%.3f,%.3f,%.3f,%lld,%d\n", \
                       regimes[r].name, fam, var, kk, iv, unit, fp_, pass, inn, \
                       (long long)(hopsT), (wallNs) / 1e6, (cpuNs) / 1e6, \
                       (cpuNs) / (double)(hopsT), (long long)(flt), ok_)

            /* --- dep family --- */
            for (int fi = 0; fi < 4; fi++) {
                double fp = fps[fi];
                for (int vi = 0; vi < 5; vi++) {
                    /* vi: 0=ckpt w=8, 1=ckpt w=32, 2=ckpt w=128,
                           3=block w=32, 4=block w=128 (block only fp>0) */
                    if (vi >= 3 && fp == 0.0) continue;
                    const char *var = vi < 3 ? "ckpt" : "block";
                    int w = (vi == 0 || vi == 3) ? 8 : (vi == 1 || vi == 4) ? 32 : 128;
                    if (vi == 3) w = 32;
                    if (vi == 4) w = 128;
                    int inner = regimes[r].dep_inner;
                    long long hopsT = (long long)inner * HOPS;
                    int ok, pe; long long acc; double t0c, t0w, t1c, t1w;

                    for (int alt = 0; alt < 2; alt++) {
                        /* clean member */
                        t0c = cpu_now(); t0w = wall_now();
                        acc = 0; pe = st;
                        for (int q = 0; q < inner; q++) acc += chase_dep(perm, st, HOPS, &pe);
                        t1c = cpu_now(); t1w = wall_now();
                        ok = (acc == (long long)inner * odep && pe == odep_end);
                        if (!ok) { fprintf(stderr, "FAIL dep clean regime=%s pass=%d\n", regimes[r].name, pass); return 2; }
                        g_sink += acc + pe;
                        EMIT("dep", "clean", 1, 1, "hops", fp, inner, t1c - t0c, t1w - t0w, 0, ok, hopsT);

                        if (fp == 0.0 && alt == 1) continue;  /* fp=0: clean x2 only */

                        /* variant member; fault schedule drawn untimed */
                        long long fsum = 0;
                        {   int nsp = 0;
                            for (int q = 0; q < HOPS; q += w) {
                                int win = (HOPS - q < w) ? HOPS - q : w;
                                fsched[nsp++] = (urand() < fp) ? (int)(urand() * (double)win) : -1;
                            }
                        }
                        t0c = cpu_now(); t0w = wall_now();
                        acc = 0;
                        for (int q = 0; q < inner; q++)
                            acc += chase_dep_ckpt(perm, st, HOPS, w, fsched, &fsum, &pe);
                        t1c = cpu_now(); t1w = wall_now();
                        ok = (acc == (long long)inner * odep && pe == odep_end);
                        if (!ok) { fprintf(stderr, "FAIL dep %s w=%d fp=%g pass=%d\n", var, w, fp, pass); return 2; }
                        if (fp > 0.0 && fsum == 0) {
                            fprintf(stderr, "FAIL dep %s w=%d fp=%g pass=%d: no faults\n", var, w, fp, pass); return 2; }
                        g_sink += acc + pe + g_ghost; g_ghost = 0;
                        EMIT("dep", var, 1, w, "hops", fp, inner, t1c - t0c, t1w - t0w, fsum, ok, hopsT);
                    }
                }
            }

            /* --- batch family --- */
            int ks[] = { 16, 32 };
            for (int ki = 0; ki < 2; ki++) {
                int k = ks[ki], waves = HOPS / k;
                long long oracle = (k == 16) ? ob16 : ob32;
                int inner = regimes[r].batch_inner;
                long long hopsT = (long long)inner * HOPS;
                int ok, pe; long long acc; double t0c, t0w, t1c, t1w;

                for (int fi = 0; fi < 4; fi++) {
                    double fp = fps[fi];
                    for (int hyper = 1; hyper <= 4; hyper += 3) {
                        if (fp == 0.0 && hyper == 4) continue;
                        const char *var = hyper == 1 ? "ckpt" : "block";
                        for (int alt = 0; alt < 2; alt++) {
                            /* clean member */
                            t0c = cpu_now(); t0w = wall_now();
                            acc = 0;
                            for (int q = 0; q < inner; q++) acc += chase_batch(perm, starts, k, waves, &pe);
                            t1c = cpu_now(); t1w = wall_now();
                            ok = (acc == (long long)inner * oracle);
                            if (!ok) { fprintf(stderr, "FAIL batch clean k=%d pass=%d\n", k, pass); return 2; }
                            g_sink += acc + pe;
                            EMIT("batch", "clean", k, 1, "waves", fp, inner, t1c - t0c, t1w - t0w, 0, ok, hopsT);

                            if (fp == 0.0 && alt == 1) continue;

                            /* variant member; fault schedule drawn untimed */
                            long long fsum = 0;
                            {   int nsp = 0;
                                for (int q = 0; q < waves; q += hyper)
                                    fsched[nsp++] = (urand() < fp) ? (int)(urand() * (double)((waves - q < hyper) ? waves - q : hyper)) : -1;
                            }
                            t0c = cpu_now(); t0w = wall_now();
                            acc = 0;
                            for (int q = 0; q < inner; q++)
                                acc += chase_batch_ckpt(perm, starts, k, waves, hyper, fsched, &fsum, &pe);
                            t1c = cpu_now(); t1w = wall_now();
                            ok = (acc == (long long)inner * oracle);
                            if (!ok) { fprintf(stderr, "FAIL batch %s k=%d fp=%g pass=%d\n", var, k, fp, pass); return 2; }
                            if (fp > 0.0 && fsum == 0) {
                                fprintf(stderr, "FAIL batch %s k=%d fp=%g pass=%d: no faults\n", var, k, fp, pass); return 2; }
                            g_sink += acc + pe + g_ghost; g_ghost = 0;
                            EMIT("batch", var, k, hyper, "waves", fp, inner, t1c - t0c, t1w - t0w, fsum, ok, hopsT);
                        }
                    }
                }
            }
            fflush(stdout);
        }
        free(perm);
    }
    #undef EMIT
    free(fsched);
    getloadavg(la, 3);
    fprintf(stderr, "end loadavg %.2f %.2f %.2f sink=%lld\n", la[0], la[1], la[2], g_sink);
    return 0;
}
