// P7-G18 falsifier: balanced-ternary (BT) arithmetic emulated on binary silicon.
// Compares, same element count and same operand magnitude class:
//   (A) native int32 addition (binary baseline)
//   (B) 21-trit balanced-ternary addition, trits stored as int8 (-1,0,+1), digit-serial with carry
//   (C) 63-trit balanced-ternary addition (~ 100-bit equivalent)
//   (D) packed trits: 2 trits/byte, classic Setun-style encoding (each trit 0..2 in low 2 bits), digit-serial
// Sink-checked to prevent dead-code elimination. Single thread, no SIMD.
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>

#define N (1<<20)
#define REPS 32

static double now_s(void){ struct timespec ts; clock_gettime(CLOCK_MONOTONIC,&ts); return ts.tv_sec+1e-9*ts.tv_nsec; }

// digit-serial balanced ternary add: a += b, width w trits. returns nothing; result checked.
static void bt_add(int8_t *a, const int8_t *b, int w){
    int carry = 0;
    for (int i=0;i<w;i++){
        int s = a[i] + b[i] + carry;      // range -3..3
        if (s > 1) { s -= 3; }             // normalize to -1..1
        else if (s < -1) { s += 3; }
        // s in {-1,0,1}; carry is 1 when s would have been 2 or 3? Handle via two-step:
        // simpler: recompute carry from pre-normalization
        a[i] = (int8_t)s;
    }
    (void)carry;
}
// corrected version: proper normalize step
static void bt_add2(int8_t *a, const int8_t *b, int w){
    int carry = 0;
    for (int i=0;i<w;i++){
        int s = a[i] + b[i] + carry;      // -3..3
        carry = (s > 1) - (s < -1);        // +1 / -1 / 0
        s -= 3*carry;                      // normalize to -1..1
        a[i] = (int8_t)s;
    }
    // final carry dropped (fixed-width, like hardware)
}

// packed trits: 2 bits per trit, values 0,1,2 representing -1,0,+1 (Setun-style)
static void pt_add(uint8_t *a, const uint8_t *b, int nbytes){
    unsigned carry = 0;
    for (int i=0;i<nbytes;i++){
        unsigned x = a[i], y = b[i];
        unsigned t0 = (x & 3) + (y & 3) + carry;       // 0..5
        unsigned t1 = ((x>>2)&3) + ((y>>2)&3) + (t0>2); // 0..6-ish
        unsigned t2 = ((x>>4)&3) + ((y>>4)&3) + (t1>2);
        unsigned t3 = ((x>>6)&3) + ((y>>6)&3) + (t2>2);
        carry = (t3>2);
        a[i] = (uint8_t)((t0>2 ? t0-3 : t0) | ((t1>2?t1-3:t1)<<2) | ((t2>2?t2-3:t2)<<4) | ((t3>2?t3-3:t3)<<6));
    }
}

int main(void){
    static int8_t A[N][21], B[N][21], A2[N][63], B2[N][63];
    static uint8_t P[N][11], Q[N][11]; // 44 trits packed (11 bytes*4)
    static int32_t X[N], Y[N];
    unsigned seed=12345;
    srand(seed);
    for (long i=0;i<N;i++){
        for (int t=0;t<21;t++){ int r=rand()%3-1; A[i][t]=r; B[i][t]=rand()%3-1; }
        for (int t=0;t<63;t++){ int r=rand()%3-1; A2[i][t]=r; B2[i][t]=rand()%3-1; }
        for (int b=0;b<11;b++){ P[i][b]=rand()%4; Q[i][b]=rand()%4; } // note: 3 excluded by mod? use %4 then mask below
        for (int b=0;b<11;b++){ P[i][b]&=3; Q[i][b]&=3; }
        X[i]=rand()-(1<<30); Y[i]=rand()-(1<<30);
        // zero out trit value 3 in packed arrays (invalid trit)
        for (int b=0;b<11;b++){
            for (int k=0;k<4;k++){ int sh=2*k; int v=(P[i][b]>>sh)&3; if(v==3)P[i][b]^=(3<<sh); v=(Q[i][b]>>sh)&3; if(v==3)Q[i][b]^=(3<<sh);}
        }
    }

    volatile int64_t sink=0;
    double t0,t1;
    // warmup
    sink+=X[0]+Y[0];

    t0=now_s();
    for (int r=0;r<REPS;r++) for (long i=0;i<N;i++) X[i]+=Y[i];
    t1=now_s();
    double t_bin=t1-t0;
    for (long i=0;i<N;i++) sink+=X[i];

    t0=now_s();
    for (int r=0;r<REPS;r++) for (long i=0;i<N;i++) bt_add2(A[i],B[i],21);
    t1=now_s();
    double t_bt21=t1-t0;
    for (long i=0;i<N;i++) sink+=A[i][0]+A[i][20];

    t0=now_s();
    for (int r=0;r<REPS;r++) for (long i=0;i<N;i++) bt_add2(A2[i],B2[i],63);
    t1=now_s();
    double t_bt63=t1-t0;
    for (long i=0;i<N;i++) sink+=A2[i][0]+A2[i][62];

    t0=now_s();
    for (int r=0;r<REPS;r++) for (long i=0;i<N;i++) pt_add(P[i],Q[i],11);
    t1=now_s();
    double t_pt=t1-t0;
    for (long i=0;i<N;i++) sink+=P[i][0]+P[i][10];

    printf("sink %lld\n",(long long)sink);
    printf("binary int32 add:        %.1f ns/elem  (%.2f GelemAdd/s)\n", t_bin*1e9/(REPS*N), REPS*N/t_bin/1e9);
    printf("BT 21-trit int8 serial:  %.1f ns/elem  (%.2fx slower than binary)\n", t_bt21*1e9/(REPS*N), t_bt21/t_bin);
    printf("BT 63-trit int8 serial:  %.1f ns/elem  (%.2fx slower than binary)\n", t_bt63*1e9/(REPS*N), t_bt63/t_bin);
    printf("BT packed 44-trit 2b/trit: %.1f ns/elem (%.2fx slower than binary)\n", t_pt*1e9/(REPS*N), t_pt/t_bin);
    return 0;
}
