// e_gallop.cpp — E-GALLOP: falsifier for P7-alg2/OA-2 (galloping search in
// sorted-set intersection and natural-run merge).
//
// Build: c++ -O2 -std=c++17 -o e_gallop e_gallop.cpp
// Run:   ./e_gallop <session-label> <seed-hex> <out.csv>
//
// Protocol fixed in phase7/raw/e_gallop_prereg.md BEFORE this file was built.
// Fail-closed: every timed rep's full output is memcmp-verified against an
// independent hand-written linear oracle; any mismatch exits 2.
//
// Arms (preregistered):
//   intersection: stdlib (std::set_intersection), binsearch (fixed
//     binary search per smaller-list element), gallop (exponential search
//     from cursor), gallop_hyb (EXPLORATORY: 8-step linear prefix then
//     gallop — the production Timsort-style hysteresis variant).
//   merge: stdlib (std::merge), gallop (Timsort-mode, MIN_GALLOP=7),
//     trim_bin (two binary searches trim the overlap, linear merge inside).

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <ctime>
#include <algorithm>
#include <vector>

typedef uint64_t u64;
typedef uint32_t u32;
typedef size_t   sz;

// ---------------------------------------------------------------- RNG
static u64 g_rng;
static inline u64 nextU64(void) {
    u64 z = (g_rng += 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}
static const u32 UNIVERSE_ = 1u << 24;
static inline u32 rndVal(void) { return (u32)(nextU64() >> 8) & (UNIVERSE_ - 1); }

static const sz NA = (sz)1 << 20;

static double cpu_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

// ------------------------------------------------------- dataset build
static std::vector<u32> makeSorted(sz n) {
    std::vector<u32> v;
    v.reserve(n + n / 16 + 64);
    while (v.size() < n + n / 16) v.push_back(rndVal());
    std::sort(v.begin(), v.end());
    v.erase(std::unique(v.begin(), v.end()), v.end());
    if (v.size() > n) v.resize(n);
    while (v.size() < n) { // vanishingly rare; keep exact size
        u32 x = rndVal();
        if (!std::binary_search(v.begin(), v.end(), x))
            v.insert(std::lower_bound(v.begin(), v.end(), x), x);
    }
    return v;
}

// m distinct values of a, uniformly random (partial Fisher-Yates on indices —
// placement only; no cycle property required, per prereg Sattolo note)
static std::vector<u32> pickRandomFromA(const std::vector<u32>& a, sz m) {
    std::vector<u32> idx(a.size());
    for (sz i = 0; i < idx.size(); ++i) idx[i] = (u32)i;
    std::vector<u32> out;
    out.reserve(m + 8);
    for (sz i = 0; i < m; ++i) {
        sz j = i + (sz)(nextU64() % (u64)(idx.size() - i));
        std::swap(idx[i], idx[j]);
        out.push_back(a[idx[i]]);
    }
    std::sort(out.begin(), out.end());
    return out;
}

static std::vector<u32> randNotInA(const std::vector<u32>& a, sz m) {
    std::vector<u32> out;
    out.reserve(m + 16);
    while (out.size() < m) {
        u32 x = rndVal();
        if (!std::binary_search(a.begin(), a.end(), x)) out.push_back(x);
    }
    return out;
}

static std::vector<u32> combineSorted(std::vector<u32> x, std::vector<u32> y, sz target) {
    x.insert(x.end(), y.begin(), y.end());
    std::sort(x.begin(), x.end());
    x.erase(std::unique(x.begin(), x.end()), x.end());
    if (x.size() > target) x.resize(target);
    while (x.size() < target) {
        u32 v = rndVal();
        if (!std::binary_search(x.begin(), x.end(), v))
            x.insert(std::lower_bound(x.begin(), x.end(), v), v);
    }
    return x;
}

enum Kind { X_UNIF, X_OVL, X_SKEW, X_BLOCKY, M_NAT, M_ALT, M_KSTEP, M_CLUSTER };
struct Config { const char* name; Kind kind; double p; int ratio; };

static const Config CONFIGS[] = {
    {"x_unif_r1",        X_UNIF,   0.0,   1},
    {"x_ovl_p0.001_r1",  X_OVL,   0.001,  1},
    {"x_ovl_p0.01_r1",   X_OVL,   0.01,   1},
    {"x_ovl_p0.05_r1",   X_OVL,   0.05,   1},
    {"x_ovl_p0.2_r1",    X_OVL,   0.2,    1},
    {"x_ovl_p0.5_r1",    X_OVL,   0.5,    1},
    {"x_skew_p0.001_r64",X_SKEW,  0.001, 64},
    {"x_skew_p0.1_r64",  X_SKEW,  0.1,   64},
    {"x_blocky_p0.1_r1", X_BLOCKY,0.1,    1},
    {"m_nat_r8",         M_NAT,   0.0,    8},
    {"m_nat_r64",        M_NAT,   0.0,   64},
    {"m_alt",            M_ALT,   0.0,    2},
    {"m_k8",             M_KSTEP, 0.0,    8},
    {"m_k16",            M_KSTEP, 0.0,   16},
    {"m_k32",            M_KSTEP, 0.0,   32},
    {"m_k64",            M_KSTEP, 0.0,   64},
    {"m_cluster_r64",    M_CLUSTER,0.0,  64},
};
static const int NCONFIGS = (int)(sizeof(CONFIGS) / sizeof(CONFIGS[0]));

static std::vector<u32> buildB(const Config& c, const std::vector<u32>& a) {
    sz nb;
    switch (c.kind) {
        case X_UNIF: case X_OVL: case X_BLOCKY: nb = a.size(); break;
        case X_SKEW: case M_NAT: case M_KSTEP:  nb = a.size() / (sz)c.ratio; break;
        case M_ALT:                             nb = a.size() / 2; break;
        case M_CLUSTER:                         nb = a.size() / 64; break;
        default: return {};
    }
    switch (c.kind) {
        case X_UNIF:
            return makeSorted(nb);
        case X_OVL: case X_SKEW: {
            sz m = (sz)(c.p * (double)nb);
            std::vector<u32> hits = pickRandomFromA(a, m);
            std::vector<u32> rnd  = randNotInA(a, nb - m);
            return combineSorted(hits, rnd, nb);
        }
        case X_BLOCKY: {
            sz m = (sz)(c.p * (double)nb);
            sz nclust = m / 4;
            std::vector<u32> hits;
            hits.reserve(nclust * 4 + 8);
            for (sz i = 0; i < nclust; ++i) {
                sz s = (sz)(nextU64() % (u64)(a.size() - 4));
                for (int t = 0; t < 4; ++t) hits.push_back(a[s + (sz)t]);
            }
            std::sort(hits.begin(), hits.end());
            hits.erase(std::unique(hits.begin(), hits.end()), hits.end());
            std::vector<u32> rnd = randNotInA(a, nb - hits.size());
            return combineSorted(hits, rnd, nb);
        }
        case M_NAT:
            return pickRandomFromA(a, nb);
        case M_ALT: {
            std::vector<u32> out;
            out.reserve(nb);
            for (sz i = 1; i < a.size(); i += 2) out.push_back(a[i]);
            return out;
        }
        case M_KSTEP: {
            std::vector<u32> out;
            out.reserve(nb + 1);
            for (sz i = 0; i < a.size(); i += (sz)c.ratio) out.push_back(a[i]);
            return out;
        }
        case M_CLUSTER: {
            sz m90 = nb - nb / 10;
            sz s = (sz)(nextU64() % (u64)(a.size() - m90 - 1));
            std::vector<u32> out(a.begin() + (long)s, a.begin() + (long)(s + m90));
            std::vector<u32> rest = pickRandomFromA(a, nb - m90);
            out.insert(out.end(), rest.begin(), rest.end());
            std::sort(out.begin(), out.end());
            out.erase(std::unique(out.begin(), out.end()), out.end());
            return out;
        }
    }
    return {};
}

// ------------------------------------------------------------ gallop
// First index in [lo, n) with v[idx] >= key. Caller guarantees lo < n and
// v[lo] < key. Exponential probe (lo+1, then +1,+2,+4,...) then one binary
// search inside the bounded interval. O(log gap).
static inline sz gallopLowerFrom(const u32* v, sz n, sz lo, u32 key) {
    sz step = 1;
    sz hi = lo + 1;
    while (hi < n && v[hi] < key) {
        lo = hi;
        step <<= 1;
        sz nh = lo + step;
        hi = nh > n ? n : nh;
    }
    return (sz)(std::lower_bound(v + lo + 1, v + hi, key) - v);
}

// ------------------------------------------------- intersection arms
#define NOINLINE __attribute__((noinline))

// Oracle + baseline: hand-written two-pointer linear scan (independent of
// std::set_intersection so arm 1 is verified too).
static NOINLINE sz xOracle(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    sz i = 0, j = 0, cnt = 0;
    while (i < na && j < nb) {
        if (a[i] < b[j]) ++i;
        else if (b[j] < a[i]) ++j;
        else { out[cnt++] = a[i]; ++i; ++j; }
    }
    return cnt;
}

// A1: stdlib
static NOINLINE sz xStd(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    return (sz)(std::set_intersection(a, a + na, b, b + nb, out) - out);
}

// A2: fixed binary search per smaller-list element
static NOINLINE sz xBin(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        if (cur >= nbig) break;
        const u32* pos = std::lower_bound(big + cur, big + nbig, x);
        cur = (sz)(pos - big);
        if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
    }
    return cnt;
}

// A3: gallop from cursor (preregistered primary treatment arm)
static NOINLINE sz xGallop(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        if (cur >= nbig) break;
        u32 bv = big[cur];
        if (bv < x) {
            cur = gallopLowerFrom(big, nbig, cur, x);
            if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
        } else if (bv == x) {
            out[cnt++] = x; ++cur;
        }
        // bv > x: cheap miss, cursor stays
    }
    return cnt;
}

// A4 (EXPLORATORY, declared in report): 8-step linear prefix then gallop —
// the hysteresis shape production galloping (Timsort's MIN_GALLOP) uses.
static NOINLINE sz xGallopHyb(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        if (cur >= nbig) break;
        u32 bv = big[cur];
        if (bv > x) continue;
        if (bv == x) { out[cnt++] = x; ++cur; continue; }
        sz lim = (cur + 8 < nbig) ? cur + 8 : nbig;
        sz j = cur + 1;
        while (j < lim && big[j] < x) ++j;
        if (j < lim) {
            if (big[j] == x) { out[cnt++] = x; cur = j + 1; }
            else cur = j; // big[j] > x: cheap miss
        } else {
            // scanned 8 without reaching x: gallop from j-1 (big[j-1] < x)
            cur = gallopLowerFrom(big, nbig, j - 1, x);
            if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
        }
    }
    return cnt;
}

// A5: same-code-style linear control (addendum 1) — cursor linear scan,
// identical structure to A3 minus the gallop. Attribution baseline.
static NOINLINE sz xLinCtrl(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        while (cur < nbig && big[cur] < x) ++cur;
        if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
    }
    return cnt;
}

// ---------------------------------------------------- unified arms
// Addendum 2: ONE function body containing both paths; a volatile-loaded
// flag selects gallop vs continue-linear after the shared 8-step prefix.
// Same machine code, different flag value => the delta IS the mechanism.
static volatile int g_uniOn = 1;

static NOINLINE sz xUni(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    const int on = g_uniOn; // volatile load: compiler cannot fold
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        if (cur >= nbig) break;
        u32 bv = big[cur];
        if (bv > x) continue;
        if (bv == x) { out[cnt++] = x; ++cur; continue; }
        sz lim = (cur + 8 < nbig) ? cur + 8 : nbig;
        sz j = cur + 1;
        while (j < lim && big[j] < x) ++j;
        if (j < lim) {
            if (big[j] == x) { out[cnt++] = x; cur = j + 1; }
            else cur = j;
        } else if (on) {
            cur = gallopLowerFrom(big, nbig, j - 1, x);
            if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
        } else {
            while (j < nbig && big[j] < x) ++j;
            cur = j;
            if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
        }
    }
    return cnt;
}

// Naive-form uni pair: gallop on EVERY advance (no 8-step prefix) vs pure
// linear — measures the raw-galloping insurance with clean codegen.
static NOINLINE sz xUniNaive(const u32* big, sz nbig, const u32* small, sz nsmall, u32* out) {
    const int on = g_uniOn;
    sz cur = 0, cnt = 0;
    for (sz i = 0; i < nsmall; ++i) {
        u32 x = small[i];
        if (cur >= nbig) break;
        u32 bv = big[cur];
        if (bv < x) {
            if (on) {
                cur = gallopLowerFrom(big, nbig, cur, x);
                if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
            } else {
                while (cur < nbig && big[cur] < x) ++cur;
                if (cur < nbig && big[cur] == x) { out[cnt++] = x; ++cur; }
            }
        } else if (bv == x) {
            out[cnt++] = x; ++cur;
        }
    }
    return cnt;
}

static sz xUniOn(const u32* b, sz nb, const u32* s, sz ns, u32* o)  { g_uniOn = 1; return xUni(b, nb, s, ns, o); }
static sz xUniOff(const u32* b, sz nb, const u32* s, sz ns, u32* o) { g_uniOn = 0; return xUni(b, nb, s, ns, o); }
static sz xNaiveOn(const u32* b, sz nb, const u32* s, sz ns, u32* o)  { g_uniOn = 1; return xUniNaive(b, nb, s, ns, o); }
static sz xNaiveOff(const u32* b, sz nb, const u32* s, sz ns, u32* o) { g_uniOn = 0; return xUniNaive(b, nb, s, ns, o); }

// ------------------------------------------------------- merge arms
// Oracle + baseline: hand-written two-pointer merge.
static NOINLINE void mOracle(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    sz i = 0, j = 0, k = 0;
    while (i < na && j < nb)
        out[k++] = (a[i] <= b[j]) ? a[i++] : b[j++];
    while (i < na) out[k++] = a[i++];
    while (j < nb) out[k++] = b[j++];
}

// B1: stdlib
static NOINLINE void mStd(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    std::merge(a, a + na, b, b + nb, out);
}

// B2: Timsort-mode galloping merge, MIN_GALLOP = 7
static NOINLINE void mGallop(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    sz i = 0, j = 0, k = 0;
    const int MIN_GALLOP = 7;
    int mode = 0; // 0 = linear, 1 = b winning (gallop in b), 2 = a winning
    int bWin = 0, aWin = 0;
    while (i < na && j < nb) {
        if (mode == 0) {
            if (b[j] < a[i]) {
                out[k++] = b[j++];
                if (++bWin >= MIN_GALLOP) { mode = 1; bWin = 0; aWin = 0; }
                else aWin = 0;
            } else {
                out[k++] = a[i++];
                if (++aWin >= MIN_GALLOP) { mode = 2; bWin = 0; aWin = 0; }
                else bWin = 0;
            }
        } else if (mode == 1) {
            // b winning: copy every b < a[i] in one gallop
            sz idx = (b[j] >= a[i]) ? j : gallopLowerFrom(b, nb, j, a[i]);
            while (j < idx) out[k++] = b[j++];
            mode = 0;
        } else {
            // a winning: copy every a < b[j] in one gallop
            sz idx = (a[i] > b[j]) ? i : gallopLowerFrom(a, na, i, b[j]);
            while (i < idx) out[k++] = a[i++];
            mode = 0;
        }
    }
    while (i < na) out[k++] = a[i++];
    while (j < nb) out[k++] = b[j++];
}

// B3: two binary searches trim the overlap, linear merge inside
static NOINLINE void mTrim(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    sz lo0 = (sz)(std::lower_bound(a, a + na, b[0]) - a);
    sz hiB = (sz)(std::upper_bound(b, b + nb, a[na - 1]) - b);
    u32* o = out;
    std::copy(a, a + lo0, o); o += lo0;
    sz i = lo0, j = 0;
    while (i < na && j < hiB)
        *o++ = (a[i] <= b[j]) ? a[i++] : b[j++];
    while (i < na) *o++ = a[i++];
    while (j < hiB) *o++ = b[j++];
    std::copy(b + hiB, b + nb, o);
}

// B5/B6 (addendum 2): unified gallop-merge — one body, volatile flag
// selects MIN_GALLOP=7 (gallop live) vs INT_MAX (gallop unreachable).
static NOINLINE void mUni(const u32* a, sz na, const u32* b, sz nb, u32* out) {
    const int on = g_uniOn;
    const int MIN_GALLOP = on ? 7 : (1 << 30);
    sz i = 0, j = 0, k = 0;
    int mode = 0; // 0 = linear, 1 = b winning (gallop in b), 2 = a winning
    int bWin = 0, aWin = 0;
    while (i < na && j < nb) {
        if (mode == 0) {
            if (b[j] < a[i]) {
                out[k++] = b[j++];
                if (++bWin >= MIN_GALLOP) { mode = 1; bWin = 0; aWin = 0; }
                else aWin = 0;
            } else {
                out[k++] = a[i++];
                if (++aWin >= MIN_GALLOP) { mode = 2; bWin = 0; aWin = 0; }
                else bWin = 0;
            }
        } else if (mode == 1) {
            sz idx = (b[j] >= a[i]) ? j : gallopLowerFrom(b, nb, j, a[i]);
            while (j < idx) out[k++] = b[j++];
            mode = 0;
        } else {
            sz idx = (a[i] > b[j]) ? i : gallopLowerFrom(a, na, i, b[j]);
            while (i < idx) out[k++] = a[i++];
            mode = 0;
        }
    }
    while (i < na) out[k++] = a[i++];
    while (j < nb) out[k++] = b[j++];
}

static void mUniOn(const u32* a, sz na, const u32* b, sz nb, u32* o)  { g_uniOn = 1; mUni(a, na, b, nb, o); }
static void mUniOff(const u32* a, sz na, const u32* b, sz nb, u32* o) { g_uniOn = 0; mUni(a, na, b, nb, o); }

// ------------------------------------------------------------ driver
static const int REPS = 7;
static const int WARM = 2;

static volatile u64 g_sink = 0;

struct XArm { const char* name; sz (*fn)(const u32*, sz, const u32*, sz, u32*); };
static const XArm XARMS[] = {
    {"stdlib",     xStd},
    {"binsearch",  xBin},
    {"gallop",     xGallop},
    {"gallop_hyb", xGallopHyb},
    {"lin_ctrl",   xLinCtrl},
    {"uni_gallop", xUniOn},
    {"uni_lin",    xUniOff},
    {"uni_gallop_naive", xNaiveOn},
    {"uni_lin_naive",    xNaiveOff},
};
struct MArm { const char* name; void (*fn)(const u32*, sz, const u32*, sz, u32*); };
static const MArm MARMS[] = {
    {"stdlib",   mStd},
    {"gallop",   mGallop},
    {"trim_bin", mTrim},
    {"lin_ctrl", mOracle}, // B4: same-code-style linear control (addendum 1)
    {"uni_gallop", mUniOn},
    {"uni_lin",    mUniOff},
};

int main(int argc, char** argv) {
    if (argc < 4) {
        fprintf(stderr, "usage: %s <session> <seed-hex> <out.csv>\n", argv[0]);
        return 1;
    }
    const char* session = argv[1];
    g_rng = strtoull(argv[2], nullptr, 16);
    const char* outPath = argv[3];

    double loadavg[3] = {-1, -1, -1};
    if (getloadavg(loadavg, 3) < 1) { loadavg[0] = loadavg[1] = loadavg[2] = -1; }
    fprintf(stderr, "[e_gallop] session=%s seed=%s loadavg=%.2f %.2f %.2f\n",
            session, argv[2], loadavg[0], loadavg[1], loadavg[2]);

    FILE* f = fopen(outPath, "w");
    if (!f) { fprintf(stderr, "cannot open %s\n", outPath); return 1; }
    fprintf(f, "session,config,arm,rep,cpu_ns,nelems\n");

    // dataset: shared large array A
    std::vector<u32> A = makeSorted(NA);
    fprintf(stderr, "[e_gallop] A built: n=%zu min=%u max=%u\n", A.size(), A.front(), A.back());

    // build all B's, then verify every arm against the oracle BEFORE timing
    std::vector<std::vector<u32>> Bs(NCONFIGS);
    std::vector<std::vector<u32>> oracleX(NCONFIGS), oracleM(NCONFIGS);
    std::vector<sz> hits(NCONFIGS, 0);
    sz maxB = 0;
    for (int c = 0; c < NCONFIGS; ++c) {
        Bs[c] = buildB(CONFIGS[c], A);
        if (Bs[c].size() > maxB) maxB = Bs[c].size();
        bool isMerge = (CONFIGS[c].kind >= M_NAT);
        std::vector<u32> out(A.size() + Bs[c].size() + 8);
        if (isMerge) {
            mOracle(A.data(), A.size(), Bs[c].data(), Bs[c].size(), out.data());
            out.resize(A.size() + Bs[c].size()); // merge output is exactly na+nb
            oracleM[c] = out;
        } else {
            sz cnt = xOracle(A.data(), A.size(), Bs[c].data(), Bs[c].size(), out.data());
            out.resize(cnt);
            hits[c] = cnt;
            oracleX[c] = out;
        }
        fprintf(stderr, "[e_gallop] cfg %-18s nb=%7zu %s hits=%zu\n",
                CONFIGS[c].name, Bs[c].size(), isMerge ? "merge" : "xsec", hits[c]);
    }

    std::vector<u32> outBuf(A.size() + maxB + 8);

    // --- verification pass (fail-closed): every arm, every config
    for (int c = 0; c < NCONFIGS; ++c) {
        bool isMerge = (CONFIGS[c].kind >= M_NAT);
        if (isMerge) {
            for (int ai = 0; ai < (int)(sizeof(MARMS)/sizeof(MARMS[0])); ++ai) {
                MARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
                if (memcmp(outBuf.data(), oracleM[c].data(), oracleM[c].size() * 4) != 0) {
                    fprintf(stderr, "FATAL verify: config=%s arm=%s output mismatch\n",
                            CONFIGS[c].name, MARMS[ai].name);
                    return 2;
                }
            }
        } else {
            for (int ai = 0; ai < (int)(sizeof(XARMS)/sizeof(XARMS[0])); ++ai) {
                sz cnt = XARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
                if (cnt != hits[c] || memcmp(outBuf.data(), oracleX[c].data(), cnt * 4) != 0) {
                    fprintf(stderr, "FATAL verify: config=%s arm=%s cnt=%zu want=%zu or mismatch\n",
                            CONFIGS[c].name, XARMS[ai].name, cnt, hits[c]);
                    return 2;
                }
            }
        }
    }
    fprintf(stderr, "[e_gallop] verification pass: all arms x all configs EXACT-match oracle\n");

    // --- warm + timed reps
    for (int c = 0; c < NCONFIGS; ++c) {
        bool isMerge = (CONFIGS[c].kind >= M_NAT);
        int narrm = isMerge ? (int)(sizeof(MARMS)/sizeof(MARMS[0]))
                            : (int)(sizeof(XARMS)/sizeof(XARMS[0]));
        sz denom = isMerge ? A.size() + Bs[c].size() : A.size();
        (void)denom;
        for (int w = 0; w < WARM; ++w) {
            for (int ai = 0; ai < narrm; ++ai) {
                if (isMerge) MARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
                else XARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
            }        }
        for (int rep = 0; rep < REPS; ++rep) {
            for (int t = 0; t < narrm; ++t) {
                int ai = (rep + t) % narrm; // circular rotation of arm order
                double t0 = cpu_ns();
                sz cnt;
                if (isMerge) {
                    MARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
                    cnt = oracleM[c].size();
                } else {
                    cnt = XARMS[ai].fn(A.data(), A.size(), Bs[c].data(), Bs[c].size(), outBuf.data());
                }
                double t1 = cpu_ns();
                // fail-closed per-rep verification (outside timed region)
                const std::vector<u32>& ref = isMerge ? oracleM[c] : oracleX[c];
                if (cnt != ref.size() || memcmp(outBuf.data(), ref.data(), cnt * 4) != 0) {
                    fprintf(stderr, "FATAL rep-verify: config=%s arm=%s rep=%d\n",
                            CONFIGS[c].name, isMerge ? MARMS[ai].name : XARMS[ai].name, rep);
                    fclose(f);
                    return 2;
                }
                g_sink += outBuf[0] + outBuf[cnt / 2] + outBuf[cnt - 1] + (u32)cnt;
                fprintf(f, "%s,%s,%s,%d,%.0f,%zu\n", session, CONFIGS[c].name,
                        isMerge ? MARMS[ai].name : XARMS[ai].name, rep, t1 - t0, cnt);
            }
        }
    }
    fclose(f);
    fprintf(stderr, "[e_gallop] done. sink=%llu\n", (unsigned long long)g_sink);
    return 0;
}
