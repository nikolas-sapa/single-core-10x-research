// bench.c -- E1/E2 experiment: software ceiling on unchanged hardware.
// Three kernel archetypes (W1 branchy, W2 pointer-chase, W3 regular numeric).
// Compile: make -f Makefile  (see same directory)
// Run:     ./bench_o0 ; ./bench_o2 ; results go to stdout CSV.
//
// IMPORTANT: measurements are machine- and environment-specific. Record
// machine model, OS, compiler version, and frequency policy in the results
// file. Never copy numbers between result files.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define N (1 << 20)
#define REPS 8

static unsigned long long rdtsc_seed = 88172645463325252ULL;
static unsigned long long xorshift(void) {
    rdtsc_seed ^= rdtsc_seed << 13; rdtsc_seed ^= rdtsc_seed >> 7;
    rdtsc_seed ^= rdtsc_seed << 17; return rdtsc_seed;
}

// W1: branchy integer (data-dependent control flow)
static long long branchy(const int *a, int n) {
    long long acc = 0;
    for (int i = 0; i < n; i++) {
        if (a[i] & 1) acc += a[i] ^ 0x5a5a;
        else          acc -= a[i] & 0x3c3c;
    }
    return acc;
}

// W2: pointer chasing (irregular memory)
static long long chase(const int *next, int n, int start) {
    long long acc = 0; int p = start;
    for (int i = 0; i < n; i++) { p = next[p]; acc += p; }
    return acc;
}

// W3: regular numeric
static double numeric(const float *x, const float *y, int n) {
    double acc = 0;
    for (int i = 0; i < n; i++) acc += (double)x[i] * y[i] + 1.0;
    return acc;
}

static double now_ns(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

int main(void) {
    int *a = malloc(N * sizeof *a), *next = malloc(N * sizeof *next);
    float *x = malloc(N * sizeof *x), *y = malloc(N * sizeof *y);
    for (int i = 0; i < N; i++) {
        a[i] = (int)(xorshift() & 0xffff);
        x[i] = (float)(xorshift() & 0xffff) / 65536.0f - 0.5f;
        y[i] = (float)(xorshift() & 0xffff) / 65536.0f - 0.5f;
        next[i] = (int)(xorshift() & (N - 1));
    }
    // pointer chase over a REAL random permutation (Fisher-Yates), opaque to
    // the compiler. CORRECTION (Phase 2, lane 7): the original multiplicative
    // map sent index 0 to itself and start=0 chased a self-loop at index 0,
    // measuring an L1-resident constant load, not a pointer chase. Fixed here;
    // corrected results in experiments/results/E2_software_ceiling.md.
    int *perm = next; // reuse buffer
    for (int i = 0; i < N; i++) perm[i] = i;
    for (int i = N - 1; i > 0; i--) {
        int j = (int)(xorshift() % (unsigned)i); /* SATTOLO: j in [0,i-1] -> single cycle, no self-cache (rho audit, phase5) */
        int t = perm[i]; perm[i] = perm[j]; perm[j] = t;
    }

    double t0, t1; volatile long long sink = 0; volatile double dsink = 0;
    int reps = REPS; (void)reps;

    t0 = now_ns();
    for (int r = 0; r < REPS; r++) sink += branchy(a, N);
    t1 = now_ns();
    printf("W1_branchy, %.1f ms/op\n", (t1 - t0) / 1e6 / REPS);

    t0 = now_ns();
    for (int r = 0; r < REPS; r++) sink += chase(next, N, 0);
    t1 = now_ns();
    printf("W2_chase, %.1f ms/op\n", (t1 - t0) / 1e6 / REPS);

    t0 = now_ns();
    for (int r = 0; r < REPS; r++) dsink += numeric(x, y, N);
    t1 = now_ns();
    printf("W3_numeric, %.1f ms/op\n", (t1 - t0) / 1e6 / REPS);

    fprintf(stderr, "sink=%lld dsink=%f\n", sink, dsink);
    free(a); free(next); free(x); free(y);
    return 0;
}
