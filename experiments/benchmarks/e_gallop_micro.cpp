// e_gallop_micro.cpp — isolate the m_loop-shape effect on m_alt-like data:
// ternary-select vs if/else vs if/else+counters (the gallop linear mode) vs
// std::merge, identical data, interleaved timing rounds.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <ctime>
#include <algorithm>
#include <vector>
typedef uint64_t u64; typedef uint32_t u32; typedef size_t sz;
static u64 g_rng;
static inline u64 nextU64(void){u64 z=(g_rng+=0x9E3779B97F4A7C15ULL);z=(z^(z>>30))*0xBF58476D1CE4E5B9ULL;z=(z^(z>>27))*0x94D049BB133111EBULL;return z^(z>>31);}
static double cpu_ns(void){struct timespec ts;clock_gettime(CLOCK_PROCESS_CPUTIME_ID,&ts);return (double)ts.tv_sec*1e9+(double)ts.tv_nsec;}

__attribute__((noinline)) void vTernary(const u32*a,sz na,const u32*b,sz nb,u32*o){
    sz i=0,j=0,k=0; while(i<na&&j<nb) o[k++]=(a[i]<=b[j])?a[i++]:b[j++];
    while(i<na)o[k++]=a[i++]; while(j<nb)o[k++]=b[j++];
}
__attribute__((noinline)) void vIfElse(const u32*a,sz na,const u32*b,sz nb,u32*o){
    sz i=0,j=0,k=0;
    while(i<na&&j<nb){ if(a[i]<=b[j]) o[k++]=a[i++]; else o[k++]=b[j++]; }
    while(i<na)o[k++]=a[i++]; while(j<nb)o[k++]=b[j++];
}
__attribute__((noinline)) void vCounters(const u32*a,sz na,const u32*b,sz nb,u32*o){
    sz i=0,j=0,k=0; int bWin=0,aWin=0; const int M=7;
    while(i<na&&j<nb){
        if(b[j]<a[i]){ o[k++]=b[j++]; if(++bWin>=M){bWin=0;aWin=0;} else aWin=0; }
        else{ o[k++]=a[i++]; if(++aWin>=M){bWin=0;aWin=0;} else bWin=0; }
    }
    while(i<na)o[k++]=a[i++]; while(j<nb)o[k++]=b[j++];
}
__attribute__((noinline)) void vStd(const u32*a,sz na,const u32*b,sz nb,u32*o){
    std::merge(a,a+na,b,b+nb,o);
}
int main(int argc,char**argv){
    g_rng = argc>1 ? strtoull(argv[1],0,16) : 1;
    const sz NA=1u<<20;
    std::vector<u32> A; A.reserve(NA+64);
    while(A.size()<NA+16) A.push_back((u32)(nextU64()>>8)&((1u<<24)-1));
    std::sort(A.begin(),A.end()); A.resize(NA);
    std::vector<u32> B; B.reserve(NA/2+8);
    for(sz i=1;i<A.size();i+=2) B.push_back(A[i]); // m_alt shape
    std::vector<u32> o(A.size()+B.size()+8), ref(A.size()+B.size()+8);
    vTernary(A.data(),A.size(),B.data(),B.size(),ref.data());
    const char* names[]={"ternary","if_else","counters","std_merge"};
    typedef void(*F)(const u32*,sz,const u32*,sz,u32*);
    F fs[]={vTernary,vIfElse,vCounters,vStd};
    for(int w=0;w<3;++w) for(int a=0;a<4;++a){ fs[a](A.data(),A.size(),B.data(),B.size(),o.data()); if(memcmp(o.data(),ref.data(),(A.size()+B.size())*4)) { printf("MISMATCH %s\n",names[a]); return 2; } }
    for(int r=0;r<10;++r) for(int a=0;a<4;++a){
        double t0=cpu_ns(); for(int it=0;it<20;++it) fs[a](A.data(),A.size(),B.data(),B.size(),o.data());
        double t1=cpu_ns();
        printf("rep%d,%s,%.0f\n",r,names[a],(t1-t0)/20);
    }
    return 0;
}
