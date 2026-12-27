// D7 Experiment 2: Interaction test — software batching (E2b-style issue/use
// decoupling) x compressed representation.
//
// Node pool: 2^28 nodes. WIDE node = {u32 next; u32 val} = 8 B (2 GB pool).
// NARROW node = u32 next only (4 B, 1 GB pool) — payload derived as next&0xFFF,
// i.e. the "decompression" is a real ALU step on every access.
// Chain structure: Sattulo's algorithm gives a SINGLE-cycle permutation over
// all 2^28 nodes — a 2^20-hop walk provably never revisits a node. (A naive
// random functional graph enters its rho-cycle after ~sqrt(N) hops and the
// benchmark silently degenerates to cache latency — found and fixed here.)
// Regime: post-L2 dependent-load (measured ~20-40 ns/hop at this footprint;
// 80-120 ns/hop at 4 GB footprint, noisy run to run on this machine).
//
// Variants:
//   A. wide, serial chains            (latency-bound baseline)
//   B. wide, 8 chains interleaved     (batching only)
//   C. narrow, serial                 (compression only; decode inline)
//   D. narrow, 8 chains interleaved   (batching + compression)
//   E. narrow, decode-then-chase:     next node loaded+decoded one iteration
//                                     AHEAD into staging (software-pipelined
//                                     decode), 8 chains in flight
//   F. wide, 16 chains interleaved    (batching headroom)
// 3 interleaved reps per variant; per-rep times printed, analysis takes min.
// Sink: sum of payload over all hops; all variants MUST match A.
// Build: cc -O2 -arch arm64 -o exp2_batch_compress exp2_batch_compress.c
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#define NODES (1u << 28)
#define HOPS  (1 << 20)
#define CHAINS 16
#define HOPSPERC (HOPS / CHAINS)
#define REPS 3

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void){rs^=rs<<13;rs^=rs>>7;rs^=rs<<17;return rs;}
static double now(void){struct timespec ts;clock_gettime(CLOCK_MONOTONIC,&ts);return ts.tv_sec*1e9+ts.tv_nsec;}
#define VALOF(nx) ((nx)&0xFFFu)

typedef struct { unsigned next, val; } Wide;
static Wide *w;
static unsigned *narrow;            // u32 next per node ("compressed")
static unsigned starts[CHAINS];

int main(void){
    // build single-cycle permutation (Sattulo), then materialize both layouts
    unsigned *perm=malloc(sizeof(unsigned)*(size_t)NODES);
    for(unsigned i=0;i<NODES;i++) perm[i]=i;
    for(unsigned i=NODES-1;i>0;i--){
        unsigned j=(unsigned)(xs()%(unsigned long long)i); // uniform [0,i)
        unsigned t=perm[i];perm[i]=perm[j];perm[j]=t;
    }
    w=malloc(sizeof(Wide)*(size_t)NODES);
    for(unsigned i=0;i<NODES;i++){ w[i].next=perm[i]; w[i].val=perm[i]&0xFFF; }
    narrow=malloc(sizeof(unsigned)*(size_t)NODES);
    for(unsigned i=0;i<NODES;i++) narrow[i]=perm[i];
    free(perm);
    for(int c=0;c<CHAINS;c++){ starts[c]=xs()&(NODES-1); }

    volatile unsigned long long sink=0; double t0,t1;
    unsigned long long s[6]={0,0,0,0,0,0};

    for(int rep=0;rep<REPS;rep++){
        // A: wide serial (ground truth)
        t0=now();
        for(int c=0;c<CHAINS;c++){ unsigned cur=starts[c];
            for(int h=0;h<HOPSPERC;h++){ s[0]+=w[cur].val; cur=w[cur].next; } }
        t1=now(); printf("rep%d A wide_serial     %.2f ms\n",rep,(t1-t0)/1e6);

        // B: wide, 8 chains interleaved (two groups of 8)
        t0=now();
        for(int grp=0;grp<2;grp++){
          unsigned cur[8]; for(int c=0;c<8;c++)cur[c]=starts[grp*8+c];
          for(int h=0;h<HOPSPERC;h++)
            for(int c=0;c<8;c++){ s[1]+=w[cur[c]].val; cur[c]=w[cur[c]].next; } }
        t1=now(); printf("rep%d B wide_batch8     %.2f ms\n",rep,(t1-t0)/1e6);

        // C: narrow serial (inline decode)
        t0=now();
        for(int c=0;c<CHAINS;c++){ unsigned cur=starts[c];
            for(int h=0;h<HOPSPERC;h++){ unsigned nx=narrow[cur];
                s[2]+=VALOF(nx); cur=nx; } }
        t1=now(); printf("rep%d C narrow_serial   %.2f ms\n",rep,(t1-t0)/1e6);

        // D: narrow, 8 chains interleaved (two groups)
        t0=now();
        for(int grp=0;grp<2;grp++){
          unsigned cur[8]; for(int c=0;c<8;c++)cur[c]=starts[grp*8+c];
          for(int h=0;h<HOPSPERC;h++)
            for(int c=0;c<8;c++){ unsigned nx=narrow[cur[c]];
                s[3]+=VALOF(nx); cur[c]=nx; } }
        t1=now(); printf("rep%d D narrow_batch8   %.2f ms\n",rep,(t1-t0)/1e6);

        // E: decode-then-chase: current node decoded into staging one iteration
        // AHEAD (load issued early), 8 chains in flight, two groups of 8.
        t0=now();
        for(int grp=0;grp<2;grp++){
          unsigned cur[8],st_next[8],st_val[8];
          for(int c=0;c<8;c++)cur[c]=starts[grp*8+c];
          for(int c=0;c<8;c++){ unsigned nx=narrow[cur[c]];
              st_next[c]=nx; st_val[c]=VALOF(nx); }
          for(int h=0;h<HOPSPERC;h++)
            for(int c=0;c<8;c++){
                s[4]+=st_val[c];
                unsigned nx=st_next[c];
                unsigned wd=narrow[nx];     // load for NEXT iteration, early
                st_next[c]=wd; st_val[c]=VALOF(wd);
                cur[c]=nx; }
        }
        t1=now(); printf("rep%d E narrow_dec_then %.2f ms\n",rep,(t1-t0)/1e6);

        // F: wide, 16 chains interleaved
        t0=now();
        { unsigned cur[CHAINS]; for(int c=0;c<CHAINS;c++)cur[c]=starts[c];
          for(int h=0;h<HOPSPERC;h++)
            for(int c=0;c<CHAINS;c++){ s[5]+=w[cur[c]].val; cur[c]=w[cur[c]].next; } }
        t1=now(); printf("rep%d F wide_batch16    %.2f ms\n",rep,(t1-t0)/1e6);
    }

    fprintf(stderr,"sinks %llu %llu %llu %llu %llu %llu\n",
        s[0],s[1],s[2],s[3],s[4],s[5]);
    return 0;
}
