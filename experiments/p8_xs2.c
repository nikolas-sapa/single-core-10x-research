// p8_xs2.c — P8 deep-dive: generalization of the P7-X-S2 incremental-BFS result.
// See phase7/raw/p8_xs2_prereg.md (written before any timing).
//
// Arms: A = full campaign CSR recompute (fair baseline; per epoch)
//       B = per-edit sequential repair (SES/SI class; == P7-X-S2 arm B)
//       S = bulk epoch repair (SWSF-FP class): apply all edits, then one label-correcting pass
//       H5 / H2 = S + SES-style recomputation threshold (rebuild if epoch pops > 5% / 25% of NV)
// Families (--fam): r = uniform random D=5 (P7's family); sf = scale-free in-degrees
//   (dst = floor(NV*sqrt(u)), Zipf-like); road = grid E,S + 2 local (<=8 manhattan), D~4;
//   mesh = torus N,S,E,W + diagonal, D=5.  NV = GV^2 (448^2 scaled, 1414^2 full).
// Regimes (--reg): mix (50/50 del/ins, pool0=NE/25, P7 semantics), dec (deletions only),
//   ins (insertions only, pool0 = NE/2; initial BFS on the sparser graph — pure decreases).
//
// Correctness: --mode verify compares the FULL dist map against an independently structured
// from-scratch BFS after EVERY epoch (fail-closed, exit 1). Cross-arm sink equality enforced
// by the analyzer (identical seeded streams across arms: repairs make no RNG calls).
//
// stdout row (--mode time):
// p8,sess,arm,fam,reg,batch,rep,seq,epochs,cpu_ns,wall_ns,sink,reached,ns_apply,ns_rep,ns_rec,pops,rebuilds,maxrss_kb
// stderr: "INIT ..." line (init timings + byte accounting), per-pass diagnostics.

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <limits.h>
#include <sys/resource.h>
#include <math.h>

#ifdef FULLSCALE
#define GVSZ 1414
#else
#define GVSZ 448
#endif
#define NVERT ((int)GVSZ*(int)GVSZ)
#ifndef EPOCHS
#define EPOCHS 40
#endif
#define SRC 0

static int NV, NE, DEG;
static int *esrc_a, *edst_a;        /* canonical edge arrays */
static int *orow, *oeid;            /* out-CSR: slot -> edge id */
static int *irow, *in_eid;          /* in-CSR: slot -> edge id (repair structure) */
static int *isl;                    /* edge -> original in-slot */
static unsigned char *ealive, *retired;
static int *enext, *ehead;          /* overflow in-adjacency for dst-changed edges */
static int *distv, *pedge;          /* maintained map: dist -1 = unreached; pedge = tree edge id */
static unsigned char *lowf; /* bulk: dist lowered since last processed */
static int *distO;                  /* oracle map */
static int *q1, *q2;                /* BFS queues / oracle frontiers */
static int *fq; static unsigned *fqstamp; static unsigned fsq = 1;
static int fqh, fqt, fqcnt;
static int *pool; static long pool_n, pool_cap, pool0sz;
static int *poolsnap; static long poolsnap_n;
static int *brkv; static int brkn;          /* bulk: broken-tree heads
                                             */
static int *inse, *insv; static int ins_n;
static unsigned long long sink; static long long reached_final;
static double t_apply, t_rep, t_rec;
static long long pops_total, rebuilds;
static const char *g_reg;

static unsigned long long rs;
static inline unsigned long long rng(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs*2685821657736338717ULL; }
static double now_ns(void){ struct timespec ts; clock_gettime(CLOCK_PROCESS_CPUTIME_ID,&ts); return ts.tv_sec*1e9+(double)ts.tv_nsec; }
static void die(const char*m){ fprintf(stderr,"FATAL: %s\n",m); exit(2); }
static void* xm(size_t n,const char*w){ void*p=malloc(n); if(!p){fprintf(stderr,"FATAL malloc %s\n",w);exit(2);} return p; }

/* ---------------- graph generation ---------------- */
static int gen_edges(int fam){
    int ne=0;
    if(fam==0){ const int D=5; ne=NV*D;                       /* uniform random */
        for(int e=0;e<ne;e++){ esrc_a[e]=e/D; edst_a[e]=(int)(rng()%(unsigned)NV); } }
    else if(fam==1){ const int D=5; ne=NV*D;                  /* scale-free in-degrees */
        for(int e=0;e<ne;e++){
            esrc_a[e]=e/D;
            int v;
            do{ double u=(double)(rng()>>11)/9007199254740992.0;
                v=(int)(sqrt(u)*(double)NV); if(v>=NV) v=NV-1;
            } while(v==esrc_a[e]);
            edst_a[e]=v; } }
    else if(fam==2){ const int g=GVSZ;                        /* road-like grid */
        for(int i=0;i<g;i++) for(int j=0;j<g;j++){
            const int v=i*g+j;
            if(j+1<g){ esrc_a[ne]=v; edst_a[ne]=v+1; ne++; }
            if(i+1<g){ esrc_a[ne]=v; edst_a[ne]=v+g; ne++; }
            for(int k=0;k<2;k++){
                int dx,dy;
                do{ dx=(int)(rng()%17)-8; dy=(int)(rng()%17)-8; }
                while((dx==0&&dy==0)||i+dy<0||i+dy>=g||j+dx<0||j+dx>=g);
                esrc_a[ne]=v; edst_a[ne]=(i+dy)*g+(j+dx); ne++;
            }
        } }
    else { const int g=GVSZ, D=5;                             /* mesh torus */
        ne=NV*D;
        for(int i=0;i<g;i++) for(int j=0;j<g;j++){
            const int v=i*g+j, b=v*D;
            esrc_a[b+0]=v; edst_a[b+0]=((i+1)%g)*g+j;
            esrc_a[b+1]=v; edst_a[b+1]=((i+g-1)%g)*g+j;
            esrc_a[b+2]=v; edst_a[b+2]=i*g+(j+1)%g;
            esrc_a[b+3]=v; edst_a[b+3]=i*g+(j+g-1)%g;
            esrc_a[b+4]=v; edst_a[b+4]=((i+1)%g)*g+(j+1)%g;
        } }
    return ne;
}

static void build_graph(int fam){
    int *cnt=xm((size_t)(NV+1)*sizeof(int),"cnt");
    int *cur=xm((size_t)(NV+1)*sizeof(int),"cur");
    NE=gen_edges(fam);
    memset(cnt,0,(size_t)(NV+1)*sizeof(int));
    for(int e=0;e<NE;e++) cnt[esrc_a[e]]++;
    int acc=0; for(int v=0;v<NV;v++){ orow[v]=acc; cur[v]=acc; acc+=cnt[v]; } orow[NV]=acc;
    for(int e=0;e<NE;e++) oeid[cur[esrc_a[e]]++]=e;
    memset(cnt,0,(size_t)(NV+1)*sizeof(int));
    for(int e=0;e<NE;e++) cnt[edst_a[e]]++;
    acc=0; for(int v=0;v<NV;v++){ irow[v]=acc; cur[v]=acc; acc+=cnt[v]; } irow[NV]=acc;
    for(int e=0;e<NE;e++){ int s=cur[edst_a[e]]++; in_eid[s]=e; isl[e]=s; }
    memset(ealive,1,(size_t)NE); memset(retired,0,(size_t)NE);
    for(int v=0;v<NV;v++) ehead[v]=-1;
    free(cnt); free(cur);
}

static void predelete(long want){
    pool_n=0;
    for(long i=0;i<want;i++){
        long e=(i*(long)NE)/want;
        ealive[e]=0; pool[pool_n++]=e;
    }
    memcpy(poolsnap,pool,(size_t)pool_n*sizeof(int));
    poolsnap_n=pool_n;
}

/* ---------------- BFS kernels ---------------- */
__attribute__((noinline)) static void bfs_par(int*d,int*pe,int*qa,int*qb){
    memset(d,0xFF,(size_t)NV*sizeof(int)); memset(pe,0xFF,(size_t)NV*sizeof(int));
    int cn=1,lv=0; d[SRC]=0; qa[0]=SRC;
    while(cn){
        int nn=0; lv++;
        for(int i=0;i<cn;i++){
            const int v=qa[i];
            for(int s=orow[v];s<orow[v+1];s++){
                const int e=oeid[s];
                if(!ealive[e]) continue;
                const int u=edst_a[e];
                if(d[u]<0){ d[u]=lv; pe[u]=e; qb[nn++]=u; }
            }
        }
        int*t=qa; qa=qb; qb=t; cn=nn;
    }
}

__attribute__((noinline)) static void bfs_oracle(int*d,int*f1,int*f2){
    memset(d,0xFF,(size_t)NV*sizeof(int));
    int n1=1,lv=0; d[SRC]=0; f1[0]=SRC;
    while(n1>0){
        int n2=0; lv++;
        for(int k=0;k<n1;k++){
            const int v=f1[k];
            for(int s=orow[v];s<orow[v+1];s++){
                const int e=oeid[s];
                if(ealive[e]){ const int u=edst_a[e]; if(d[u]==-1){ d[u]=lv; f2[n2++]=u; } }
            }
        }
        for(int k=0;k<n2;k++) f1[k]=f2[k];
        n1=n2;
    }
}

/* ---------------- repair machinery ---------------- */
static inline void fq_reset(void){ fqh=fqt=fqcnt=0; fsq++; }
static inline void fq_push(int v){
    if(fqstamp[v]==(unsigned)fsq) return;
    if(fqcnt>=NV) die("fq overflow");
    fqstamp[v]=fsq; fq[fqt]=v; if(++fqt>=NV) fqt=0; fqcnt++;
}
static inline int fq_pop(void){
    const int v=fq[fqh]; if(++fqh>=NV) fqh=0; fqcnt--; fqstamp[v]=0; return v;
}

static inline int best_parent(int x,int*be){
    int best=INT_MAX; *be=-1;
    for(int s=irow[x];s<irow[x+1];s++){
        const int e=in_eid[s];
        if(!ealive[e]||retired[e]) continue;
        const int w=esrc_a[e];
        if(w==x) continue;
        if(distv[w]>=0){ const int nd=distv[w]+1; if(nd<best){best=nd;*be=e;} }
    }
    for(int e=ehead[x];e>=0;e=enext[e]){
        const int w=esrc_a[e];
        if(w==x) continue;
        if(distv[w]>=0){ const int nd=distv[w]+1; if(nd<best){best=nd;*be=e;} }
    }
    return best;
}

static inline void push_children(int x){
    for(int s=orow[x];s<orow[x+1];s++){
        const int e=oeid[s];
        if(!ealive[e]) continue;
        const int y=edst_a[e];
        if(pedge[y]==e) fq_push(y);
    }
}

/* ---- arm B: sequential per-edit repair (SES/SI class) ---- */
static void del_repair(int e){
    const int v=edst_a[e];
    if(pedge[v]!=e) return;
    fq_reset(); fq_push(v);
    while(fqcnt){
        const int x=fq_pop(); pops_total++;
        int be; const int best=best_parent(x,&be);
        if(distv[x]>=0 && best<distv[x]) die("B increase monotonicity violated");
        const int nb=(best==INT_MAX)?-1:best;
        if(nb==distv[x]){ if(nb>=0 && be!=pedge[x]) pedge[x]=be; continue; }
        distv[x]=nb; pedge[x]=(nb<0)?-1:be;
        push_children(x);
    }
}

static void ins_cascade(int e,int u,int v){
    if(distv[u]<0) return;
    const int nd=distv[u]+1;
    if(distv[v]>=0 && nd>=distv[v]) return;
    distv[v]=nd; pedge[v]=e;
    fq_reset(); fq_push(v);
    while(fqcnt){
        const int x=fq_pop(); pops_total++;
        const int dx1=distv[x]+1;
        for(int s=orow[x];s<orow[x+1];s++){
            const int e2=oeid[s];
            if(!ealive[e2]) continue;
            const int y=edst_a[e2];
            if(distv[y]<0||dx1<distv[y]){ distv[y]=dx1; pedge[y]=e2; fq_push(y); }
        }
    }
}

/* ---- arms S/H: bulk epoch repair (SWSF class) ---- */
static void relax_out(int x){
    const int dx1=distv[x]+1;
    for(int s=orow[x];s<orow[x+1];s++){
        const int e2=oeid[s];
        if(!ealive[e2]) continue;
        const int y=edst_a[e2];
        if(distv[y]<0||dx1<distv[y]){ distv[y]=dx1; pedge[y]=e2; lowf[y]=1; fq_push(y); }
    }
}

static void bulk_repair(int thr_pct){
    fq_reset();
    for(int i=0;i<brkn;i++) fq_push(brkv[i]);
    for(int i=0;i<ins_n;i++){
        const int e=inse[i], v=insv[i], u=esrc_a[e];
        if(distv[u]>=0 && (distv[v]<0||distv[u]+1<distv[v])){
            distv[v]=distv[u]+1; pedge[v]=e; lowf[v]=1; fq_push(v);
        }
    }
    long pthis=0; int aborted=0;
    while(fqcnt){
        const int x=fq_pop(); pops_total++; pthis++;
        if(thr_pct && (long long)pthis*100LL > (long long)NV*(long long)thr_pct){ aborted=1; rebuilds++; break; }
        int be; const int best=best_parent(x,&be);
        const int nb=(best==INT_MAX)?-1:best;
        if(nb==distv[x]){
            if(lowf[x]){ lowf[x]=0; relax_out(x); }
            if(nb>=0 && be!=pedge[x]) pedge[x]=be;
            continue;
        }
        const int raise=(distv[x]>=0)&&(nb>distv[x]||nb<0);
        distv[x]=nb; pedge[x]=(nb<0)?-1:be; lowf[x]=0;
        if(raise) push_children(x); else relax_out(x);
    }
    if(aborted){ const double a=now_ns(); bfs_par(distv,pedge,q1,q2); t_rec+=now_ns()-a; }
    brkn=0; ins_n=0;
}

/* ---------------- edits ---------------- */
static void apply_one(const int arm){
    int is_ins;
    if(g_reg[0]=='d') is_ins=0;
    else if(g_reg[0]=='i') is_ins=1;
    else is_ins=(pool_n>0)&&(int)(rng()&1ULL);
    if(is_ins){
        if(pool_n<=0) die("pool empty (ins regime under-sized)");
        const long idx=(long)(rng()%(unsigned long long)pool_n);
        const int e=pool[idx];
        pool[idx]=pool[--pool_n];
        const int u=esrc_a[e];
        const int v=(int)(rng()%(unsigned)NV);
        const double a=now_ns();
        retired[e]=1;
        edst_a[e]=v;
        enext[e]=ehead[v]; ehead[v]=e;
        ealive[e]=1;
        t_apply+=now_ns()-a;
        if(arm=='B'){ const double r=now_ns(); ins_cascade(e,u,v); t_rep+=now_ns()-r; }
        else { inse[ins_n]=e; insv[ins_n++]=v; }
    } else {
        int e; do{ e=(int)(rng()%(unsigned)NE); }while(!ealive[e]);
        const double a=now_ns();
        ealive[e]=0;
        if(retired[e]){
            const int v=edst_a[e]; int*p=&ehead[v];
            while(*p!=e){ if(*p<0) die("ov unlink miss"); p=&enext[*p]; }
            *p=enext[e];
        }
        pool[pool_n++]=e;
        t_apply+=now_ns()-a;
        if(arm=='B'){ const double r=now_ns(); del_repair(e); t_rep+=now_ns()-r; }
        else if(pedge[edst_a[e]]==e) brkv[brkn++]=edst_a[e];
    }
}

static inline void sink_fold(void){
    unsigned long long s=0; long long c=0;
    for(int i=0;i<NV;i++){ const int d=distv[i]; if(d>=0){ s+=(unsigned)(d+1); c++; } }
    sink=sink*1000003ULL+s+(unsigned long long)c*0x9E3779B97F4A7C15ULL;
    reached_final=c;
}

static void recompute_full(void){
    const double a=now_ns();
    memset(distv,0xFF,(size_t)NV*sizeof(int));
    memset(pedge,0xFF,(size_t)NV*sizeof(int));
    int cn=1,lv=0; distv[SRC]=0; q1[0]=SRC;
    while(cn){
        int nn=0; lv++;
        for(int i=0;i<cn;i++){
            const int v=q1[i];
            for(int s=orow[v];s<orow[v+1];s++){
                const int e=oeid[s];
                if(!ealive[e]) continue;
                const int u=edst_a[e];
                if(distv[u]<0){ distv[u]=lv; pedge[u]=e; q2[nn++]=u; }
            }
        }
        int*t=q1; q1=q2; q2=t; cn=nn;
    }
    t_rec+=now_ns()-a;
}

static void run_pass(const int arm,const int batch,const int epochs){
    t_apply=t_rep=t_rec=0; pops_total=0; rebuilds=0;
    for(int ep=0;ep<epochs;ep++){
        for(long k=0;k<batch;k++) apply_one(arm);
        if(arm=='S') bulk_repair(0);
        else if(arm=='5') bulk_repair(5);
        else if(arm=='2') bulk_repair(25);
        else if(arm=='A') recompute_full();
        sink_fold();
    }
}

/* ---------------- snapshot (self-warm) ---------------- */
static unsigned char *ea0,*rt0;
static int *dst0,*enx0,*ehd0,*d0,*p0;

static void snap(void){
    memcpy(ea0,ealive,(size_t)NE); memcpy(rt0,retired,(size_t)NE);
    memcpy(dst0,edst_a,(size_t)NE*sizeof(int));
    memcpy(enx0,enext,(size_t)NE*sizeof(int));
    memcpy(ehd0,ehead,(size_t)NV*sizeof(int));
    memcpy(d0,distv,(size_t)NV*sizeof(int));
    memcpy(p0,pedge,(size_t)NV*sizeof(int));
    memcpy(poolsnap,pool,(size_t)pool_n*sizeof(int));
    poolsnap_n=pool_n;
}
static void restore(void){
    memcpy(ealive,ea0,(size_t)NE); memcpy(retired,rt0,(size_t)NE);
    memcpy(edst_a,dst0,(size_t)NE*sizeof(int));
    memcpy(enext,enx0,(size_t)NE*sizeof(int));
    memcpy(ehead,ehd0,(size_t)NV*sizeof(int));
    memcpy(distv,d0,(size_t)NV*sizeof(int));
    memcpy(pedge,p0,(size_t)NV*sizeof(int));
    pool_n=poolsnap_n;
    memcpy(pool,poolsnap,(size_t)pool_n*sizeof(int));
    fsq++; memset(fqstamp,0,(size_t)NV*sizeof(unsigned));
    fqh=fqt=fqcnt=0; brkn=0; ins_n=0; memset(lowf,0,(size_t)NV);
    sink=0;
}

int main(int argc,char**argv){
    int arm='A',fam=0,rep=0,sess=0,seq=0,epochs=EPOCHS,warm=1,batch=-1;
    const char*famstr="r",*reg="mix",*mode="time";
    for(int i=1;i<argc;i++){
        if(!strcmp(argv[i],"--arm")) arm=argv[++i][0];
        else if(!strcmp(argv[i],"--fam")) famstr=argv[++i];
        else if(!strcmp(argv[i],"--reg")) reg=argv[++i];
        else if(!strcmp(argv[i],"--batch")) batch=atoi(argv[++i]);
        else if(!strcmp(argv[i],"--rep")) rep=atoi(argv[++i]);
        else if(!strcmp(argv[i],"--sess")) sess=atoi(argv[i+1]), i++;
        else if(!strcmp(argv[i],"--seq")) seq=atoi(argv[++i]);
        else if(!strcmp(argv[i],"--epochs")) epochs=atoi(argv[++i]);
        else if(!strcmp(argv[i],"--warm")) warm=atoi(argv[++i]);
            else if(!strcmp(argv[i],"--mode")) mode=argv[++i];
        else { fprintf(stderr,"bad arg %s\n",argv[i]); return 2; }
    }
    if      (!strcmp(famstr,"r"))   fam=0;
        else if(!strcmp(famstr,"sf"))  fam=1;
        else if(!strcmp(famstr,"road"))fam=2;
        else if(!strcmp(famstr,"mesh"))fam=3;
        else die("fam");
    g_reg=reg;
    if(batch<0) batch=1000;
    NV=NVERT;
    DEG=(fam==2)?4:5;

    /* allocations (edge bound 6*NV covers road D=4 + slop; sf/random/mesh D=5) */
    const size_t EMAX=(size_t)NV*6;
    esrc_a=xm(EMAX*sizeof(int),"esrc"); edst_a=xm(EMAX*sizeof(int),"edst");
    orow=xm(((size_t)NV+1)*sizeof(int),"orow"); oeid=xm(EMAX*sizeof(int),"oeid");
    irow=xm(((size_t)NV+1)*sizeof(int),"irow"); in_eid=xm(EMAX*sizeof(int),"in_eid");
    isl=xm(EMAX*sizeof(int),"isl");
    ealive=xm(EMAX,1?"ealive":"ealive"); retired=xm(EMAX,"retired");
    enext=xm(EMAX*sizeof(int),"enext"); ehead=xm((size_t)NV*sizeof(int),"ehead");
    distv=xm((size_t)NV*4,"distv"); pedge=xm((size_t)NV*4,"pedge");
    distO=xm((size_t)NV*4,"distO");
    lowf=xm(NV,"lowf"); memset(lowf,0,NV);
    q1=xm((size_t)NV*4,"q1"); q2=xm((size_t)NV*4,"q2");
    fq=xm((size_t)NV*4,"fq"); fqstamp=xm((size_t)NV*sizeof(unsigned),"fqstamp");
    memset(fqstamp,0,(size_t)NV*sizeof(unsigned));
    brkv=xm((size_t)NV*sizeof(int),"brk"); inse=xm((size_t)NV*sizeof(int),"inse"); insv=xm((size_t)NV*sizeof(int),"insv");
    ea0=xm(EMAX,"ea0"); rt0=xm(EMAX,"rt0");
    dst0=xm(EMAX*4,"dst0"); enx0=xm(EMAX*4,"enx0"); ehd0=xm((size_t)NV*4,"ehd0");
    d0=xm((size_t)NV*4,"d0"); p0=xm((size_t)NV*4,"p0");


    const unsigned long long seed =
        0x50385238ULL*2654435761ULL
        ^ (0x9E3779B97F4A7C15ULL*(unsigned long long)(rep+1))
        ^ (0xBF58476D1CE4E5B9ULL*(unsigned long long)(sess*7919+1))
        ^ ((unsigned long long)fam*0x2545F4914F6CDD1DULL)
        ^ ((unsigned long long)(reg[0])<<24)
        ^ ((unsigned long long)batch*0x100000001B3ULL);

    const double tb0=now_ns();
    rs = seed ^ 0x0DDB1A5E5EEDC0DEULL; /* seed BEFORE generation (xorshift(0) is degenerate) */
    build_graph(fam);
    double tb=now_ns()-tb0;
    pool0sz = (reg[0]=='i') ? NE/2 : NE/25;
    pool_cap = pool0sz + (long)batch*(long)epochs + 64;
    pool=xm((size_t)pool_cap*sizeof(int),"pool");
    poolsnap=xm((size_t)(pool0sz+1)*sizeof(int),"poolsnap");
    const double tpd0=now_ns(); predelete(pool0sz); const double tpd=now_ns()-tpd0;
    const double tbfs0=now_ns(); bfs_par(distv,pedge,q1,q2); const double tbfs=now_ns()-tbfs0;
    snap();

    /* structural byte accounting (Q4) */
    const long long graph_b = (long long)(EMAX*4*2) + (long long)(NV+1)*8 + (long long)EMAX*4*3
        + (long long)NE + (long long)NV*4*2 /* q1,q2 (transient, both arms need) */;
    const long long maint_b = (long long)NV*4*2/*dist+pedge*/ + (long long)NV*4/*fq*/
        + (long long)NV*sizeof(unsigned) + (long long)NE/*retired*/
        + (long long)NE*4/*enext*/ + (long long)NV*4/*ehead*/ + (long long)pool_cap*4
        + (long long)NE*4/*isl*/ + (long long)irow[NV]*4 + (long long)(NV+1)*4;
    struct rusage ru; getrusage(RUSAGE_SELF,&ru);
    fprintf(stderr,
        "INIT fam=%c reg=%s batch=%d NV=%d NE=%d pool0=%ld build_ms=%.2f pre_ms=%.2f bfs_ms=%.2f maint_bytes=%lld graph_bytes=%lld maxrss_kb=%ld\n",
        "rsom"[fam],reg,batch,NV,NE,pool0sz,tb/1e6,tpd/1e6,tbfs/1e6,maint_b,graph_b,ru.ru_maxrss);

    if(!strcmp(mode,"init")) return 0;

    if(!strcmp(mode,"verify")){
        /* initial state gate + per-epoch full-map oracle equality; identical stream to timed */
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;
        bfs_oracle(distO,q1,q2);
        if(memcmp(distv,distO,(size_t)NV*4)){ 
            for(int i=0,n=0;i<NV&&n<8;i++) if(distv[i]!=distO[i])
                { fprintf(stderr,"MISMATCH init v=%d got=%d want=%d\n",i,distv[i],distO[i]); n++; }
            fprintf(stderr,"FAIL init arm=%c fam=%c reg=%s b=%d rep=%d\n",arm,"rsom"[fam],reg,batch,rep);
            return 1;
        }
        for(int ep=0;ep<epochs;ep++){
            for(long k=0;k<batch;k++) apply_one(arm);
            if(arm=='S') bulk_repair(0);
            else if(arm=='5') bulk_repair(5);
            else if(arm=='2') bulk_repair(25);
            else if(arm=='A') recompute_full();
            bfs_oracle(distO,q1,q2);
            if(memcmp(distv,distO,(size_t)NV*4)){
                int n=0;
                for(int i=0;i<NV&&n<8;i++) if(distv[i]!=distO[i]){
                    fprintf(stderr,"MISMATCH ep=%d v=%d got=%d want=%d\n",ep,i,distv[i],distO[i]);
                    if(n==0){
                        fprintf(stderr,"DUMP x=%d got=%d want=%d pedge=%d\n",i,distv[i],distO[i],pedge[i]);
                        for(int s2=irow[i];s2<irow[i+1];s2++){int ee=in_eid[s2];
                          fprintf(stderr,"  in-csr e=%d alive=%d ret=%d w=%d dw=%d pew=%d\n",
                            ee,ealive[ee],retired[ee],esrc_a[ee],distv[esrc_a[ee]],pedge[esrc_a[ee]]);}
            for(int e2=ehead[i];e2>=0;e2=enext[e2])
              fprintf(stderr,"  in-ovf e=%d w=%d dw=%d pew=%d\n",
                e2,esrc_a[e2],distv[esrc_a[e2]],pedge[esrc_a[e2]]);
          }
                }
                fprintf(stderr,"FAIL ep=%d arm=%c fam=%c reg=%s b=%d rep=%d\n",ep,arm,"rsom"[fam],reg,batch,rep);
                return 1;
            }
            sink_fold();
        }
        printf("p8,%d,V,%c,%c,%s,%d,%d,%d,%d,0,0,%llu,%lld,0,0,0,%lld,%ld,%ld\n",
               sess,arm,"rsom"[fam],reg,batch,rep,seq,epochs,sink,reached_final,pops_total,(long)rebuilds,ru.ru_maxrss);
        fprintf(stderr,"verify OK arm=%c fam=%c reg=%s b=%d rep=%d\n",arm,"rsom"[fam],reg,batch,rep);
        return 0;
    }

    /* self-warm then timed pass, identical stream (X-ORDER amendment protocol) */
    if(warm){
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;
        run_pass(arm,batch,epochs);
        restore();
    }
    rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;
    const double t0=now_ns();
    run_pass(arm,batch,epochs);
    const double cpu=now_ns()-t0;
    getrusage(RUSAGE_SELF,&ru);
    volatile unsigned long long keep=sink; (void)keep;
    printf("p8,%d,time,%c,%c,%s,%d,%d,%d,%d,%llu,%llu,%llu,%lld,%lld,%lld,%lld,%lld,%ld,%ld\n",
           sess,arm,"rsom"[fam],reg,batch,rep,seq,epochs,
           (unsigned long long)cpu,(unsigned long long)cpu,sink,reached_final,
           (long long)t_apply,(long long)t_rep,(long long)t_rec,
           pops_total,(long)rebuilds,ru.ru_maxrss);
    fprintf(stderr,"pass arm=%c fam=%c reg=%s b=%d rep=%d cpu_ms=%.2f pops=%lld rb=%ld apply_ms=%.2f rep_ms=%.2f rec_ms=%.2f\n",
            arm,"rsom"[fam],reg,batch,rep,cpu/1e6,pops_total,(long)rebuilds,t_apply/1e6,t_rep/1e6,t_rec/1e6);
    return 0;
}
