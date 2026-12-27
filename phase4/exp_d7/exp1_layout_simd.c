// D7 Experiment 1: Interaction test — data layout (CSR/bucket-contiguous) x SIMD (NEON)
// 2x2 factorial (+ a triple combo) on the Phase-3 canonical hash-join probe workload:
//   2^21 entries, 2^18 buckets, 2^20 probes, 25% real keys (same as /tmp/hj_redteam.c).
// Variants:
//   A. chained layout, scalar probe            (Phase-3 baseline)
//   A4. chained layout, 4 probes interleaved, scalar (isolation control for B:
//       same interleave as B, NO vector compare)
//   B. chained layout, SIMD across 4 probes    (4 chains walked in lockstep, scalar
//                                               gathers + one vector compare per step)
//   C. bucket-contiguous (CSR) layout, scalar  (Phase-3 variant D: layout only)
//   D. bucket-contiguous layout, SIMD compare  (layout + NEON 4x u32 compare)
//   E. contiguous + SIMD + batched head issue + prefetch (triple compose)
// Interaction readout: SIMD marginal on chained = B/A4; on contiguous = D/C.
// Sink: sum of matched payload values. All variants MUST print the same sink.
// Build: cc -O2 -arch arm64 -o exp1_layout_simd exp1_layout_simd.c
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#define NPROBES (1 << 20)
#define NBUCK (1 << 18)
#define POOL (1 << 21)

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void){rs^=rs<<13;rs^=rs>>7;rs^=rs<<17;return rs;}
static double now(void){struct timespec ts;clock_gettime(CLOCK_MONOTONIC,&ts);return ts.tv_sec*1e9+ts.tv_nsec;}
#define HASH(k) (((k)*2654435761u)&(NBUCK-1))

// ---- chained table (Phase-3 original)
static int head[NBUCK], nxt[POOL];
static unsigned key[POOL], val[POOL], used = 0;
static void insert_key(unsigned k, unsigned v){
    unsigned b=HASH(k);
    key[used]=k;val[used]=v;nxt[used]=head[b];head[b]=used;used++;
}
static unsigned probe_scalar_chained(unsigned k){
    unsigned b=HASH(k);unsigned s=0;
    for(int e=head[b];e!=-1;e=nxt[e]) if(key[e]==k) s+=val[e];
    return s;
}
// ---- bucket-contiguous table (CSR-style: per-bucket sorted ranges)
typedef struct { unsigned k, v; } Ent;
static Ent *ent; static int bstart[NBUCK+1];
static void build_contig(void){
    int cnt[NBUCK]; for(int b=0;b<NBUCK;b++)cnt[b]=0;
    for(int i=0;i<POOL;i++) cnt[HASH(key[i])]++;
    int sum=0; for(int b=0;b<NBUCK;b++){bstart[b]=sum;sum+=cnt[b];}
    bstart[NBUCK]=sum;
    int fill[NBUCK]; for(int b=0;b<NBUCK;b++)fill[b]=bstart[b];
    ent=malloc(sizeof(Ent)*POOL);
    for(int i=0;i<POOL;i++){unsigned b=HASH(key[i]);ent[fill[b]].k=key[i];ent[fill[b]].v=val[i];fill[b]++;}
}
static unsigned probe_scalar_contig(unsigned k){
    unsigned b=HASH(k);unsigned s=0;
    int st=bstart[b],en=bstart[b+1];
    for(int i=st;i<en;i++) if(ent[i].k==k) s+=ent[i].v;
    return s;
}

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define VV(v,li) (((unsigned*)&(v))[li])
// B: 4 independent probes in lockstep, SCALAR compare (isolation control A4).
static void probe_lockstep4_scalar(const unsigned *ks, unsigned *out){
    int e0=head[HASH(ks[0])],e1=head[HASH(ks[1])],e2=head[HASH(ks[2])],e3=head[HASH(ks[3])];
    unsigned a0=0,a1=0,a2=0,a3=0;
    int any = e0!=-1||e1!=-1||e2!=-1||e3!=-1;
    while(any){
        if(e0!=-1){ if(key[e0]==ks[0])a0+=val[e0]; e0=nxt[e0]; }
        if(e1!=-1){ if(key[e1]==ks[1])a1+=val[e1]; e1=nxt[e1]; }
        if(e2!=-1){ if(key[e2]==ks[2])a2+=val[e2]; e2=nxt[e2]; }
        if(e3!=-1){ if(key[e3]==ks[3])a3+=val[e3]; e3=nxt[e3]; }
        any=e0!=-1||e1!=-1||e2!=-1||e3!=-1;
    }
    out[0]=a0;out[1]=a1;out[2]=a2;out[3]=a3;
}
// B: 4 independent probes in lockstep. Each step performs 4 scalar loads (the
// unavoidable gathers of a chained layout) but ONE vector compare per payload
// field. Layout unchanged: same misses, vectorized compare only.
static void probe_simd_chained4(const unsigned *ks, unsigned *out){
    int e0=head[HASH(ks[0])],e1=head[HASH(ks[1])],e2=head[HASH(ks[2])],e3=head[HASH(ks[3])];
    uint32x4_t kq=vld1q_u32(ks);
    uint32x4_t acc=vdupq_n_u32(0);
    uint32x4_t one=vdupq_n_u32(1);
    int live[4]={e0,e1,e2,e3};
    int any = e0!=-1||e1!=-1||e2!=-1||e3!=-1;
    while(any){
        unsigned kv0 = (live[0]!=-1)?key[live[0]]:0;
        unsigned kv1 = (live[1]!=-1)?key[live[1]]:0;
        unsigned kv2 = (live[2]!=-1)?key[live[2]]:0;
        unsigned kv3 = (live[3]!=-1)?key[live[3]]:0;
        uint32_t kvbuf[4]={kv0,kv1,kv2,kv3};
        uint32x4_t kv=vld1q_u32(kvbuf);
        uint32x4_t m=vceqq_u32(kv,kq);
        acc=vaddq_u32(acc,vandq_u32(m,one));
        int n0=(live[0]!=-1)?nxt[live[0]]:-1;
        int n1=(live[1]!=-1)?nxt[live[1]]:-1;
        int n2=(live[2]!=-1)?nxt[live[2]]:-1;
        int n3=(live[3]!=-1)?nxt[live[3]]:-1;
        live[0]=(live[0]!=-1)?n0:-1;
        live[1]=(live[1]!=-1)?n1:-1;
        live[2]=(live[2]!=-1)?n2:-1;
        live[3]=(live[3]!=-1)?n3:-1;
        any=live[0]!=-1||live[1]!=-1||live[2]!=-1||live[3]!=-1;
    }
    vst1q_u32(out,acc);
}
// D: contiguous bucket, NEON compare of 4 packed keys per iteration.
static unsigned probe_simd_contig(int st,int en,unsigned k){
    unsigned s=0;
    uint32x4_t kq=vdupq_n_u32(k);
    uint32x4_t acc=vdupq_n_u32(0);
    uint32x4_t one=vdupq_n_u32(1);
    int i=st;
    for(;i+4<=en;i+=4){
        uint32x4x2_t t=vld2q_u32(&ent[i].k);      // de-interleave: val[0]=keys
        uint32x4_t m=vceqq_u32(t.val[0],kq);
        acc=vaddq_u32(acc,vandq_u32(m,one));
    }
    for(;i<en;i++) if(ent[i].k==k) s+=ent[i].v;
    s+=vaddvq_u32(acc);
    return s;
}
#endif

int main(void){
    for(int i=0;i<NBUCK;i++)head[i]=-1;
    for(int i=0;i<POOL;i++)insert_key((unsigned)xs(),1);
    unsigned*probes=malloc(NPROBES*sizeof*probes);
    for(int i=0;i<NPROBES;i++)probes[i]=(i%4==0)?key[xs()&(POOL-1)]:(unsigned)xs();
    build_contig();
    volatile unsigned sink=0; double t0,t1;
    unsigned long long s[6]={0,0,0,0,0,0};

    for(int rep=0;rep<3;rep++){
        // A: chained scalar
        t0=now(); for(int i=0;i<NPROBES;i++)s[0]+=probe_scalar_chained(probes[i]); t1=now();
        printf("rep%d A chain_scalar      %.2f ms\n",rep,(t1-t0)/1e6);
        // A4: chained, 4-probe lockstep, scalar compare (isolation control)
        t0=now();
        for(int i=0;i+4<=NPROBES;i+=4){unsigned o[4];probe_lockstep4_scalar(&probes[i],o);
            s[1]+=o[0]+o[1]+o[2]+o[3];}
        for(int i=(NPROBES&~3);i<NPROBES;i++)s[1]+=probe_scalar_chained(probes[i]);
        t1=now(); printf("rep%d A4 chain_lock4      %.2f ms\n",rep,(t1-t0)/1e6);
        // B: chained + SIMD across 4 probes
        t0=now();
        for(int i=0;i+4<=NPROBES;i+=4){unsigned o[4];probe_simd_chained4(&probes[i],o);
            s[2]+=o[0]+o[1]+o[2]+o[3];}
        for(int i=(NPROBES&~3);i<NPROBES;i++)s[2]+=probe_scalar_chained(probes[i]);
        t1=now(); printf("rep%d B chain_simd4       %.2f ms\n",rep,(t1-t0)/1e6);
        // C: contiguous scalar
        t0=now(); for(int i=0;i<NPROBES;i++)s[3]+=probe_scalar_contig(probes[i]); t1=now();
        printf("rep%d C contig_scalar     %.2f ms\n",rep,(t1-t0)/1e6);
        // D: contiguous + SIMD
        t0=now();
        for(int i=0;i<NPROBES;i++)s[4]+=probe_simd_contig(bstart[HASH(probes[i])],bstart[HASH(probes[i])+1],probes[i]);
        t1=now(); printf("rep%d D contig_simd       %.2f ms\n",rep,(t1-t0)/1e6);
        // E: contiguous + SIMD + batched head issue + prefetch
        t0=now();
        for(int i=0;i+4<=NPROBES;i+=4){
            int st[4],en[4];
            for(int j=0;j<4;j++){unsigned b=HASH(probes[i+j]);
                st[j]=bstart[b];en[j]=bstart[b+1];
                __builtin_prefetch(&ent[st[j]]);}
            unsigned o[4];
            for(int j=0;j<4;j++)o[j]=probe_simd_contig(st[j],en[j],probes[i+j]);
            s[5]+=o[0]+o[1]+o[2]+o[3];
        }
        for(int i=(NPROBES&~3);i<NPROBES;i++)s[5]+=probe_scalar_contig(probes[i]);
        t1=now(); printf("rep%d E contig_simd_batch %.2f ms\n",rep,(t1-t0)/1e6);
    }

    fprintf(stderr,"sinks %llu %llu %llu %llu %llu %llu\n",
        s[0],s[1],s[2],s[3],s[4],s[5]);
    return 0;
}
