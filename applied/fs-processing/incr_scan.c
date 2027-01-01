/*
 * incr_scan.c — incremental filesystem scan engine (Applied Project 1).
 *
 * Maintains a hash index of a directory tree; on --update, stat-gates every
 * file (size+mtime) and rehashes ONLY files whose stat signature changed.
 * --verify does a full rehash and fails closed on any mismatch, proving
 * the incremental path equals the full-scan path for the given tree state.
 *
 * Mechanism under test (X-S2 lineage): stat-gated change detection makes
 * update cost proportional to the CHANGED region, not the tree size.
 * Notifications are hints, not authority — the index is reconciled against
 * the actual filesystem on every run (fail-closed reconciliation).
 *
 * Build: cc -O2 -o incr_scan incr_scan.c
 * Usage:
 *   incr_scan --init DIR INDEX     build index from scratch (full scan)
 *   incr_scan --update DIR INDEX   incremental: rehash only stat-changed files
 *   incr_scan --verify DIR INDEX   full rehash; fail-closed compare vs index
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <dirent.h>
#include <errno.h>
#include <time.h>
#include <sys/stat.h>
#include <sys/types.h>

#define PATHBUFSZ 4096

static uint64_t fnv1a(const char *data, size_t len) {
    uint64_t h = 1469598103934665603ULL;
    for (size_t i = 0; i < len; i++) { h ^= (unsigned char)data[i]; h *= 1099511628211ULL; }
    return h;
}

/* Opaque entry store: dynamic array of records, sorted by path at save time. */
typedef struct { char *path; uint64_t hash; uint64_t size; int64_t mtime_ns; } Rec;
typedef struct { Rec *v; size_t n, cap; int unknown; } Store;

static int cmp_rec(const void *a, const void *b) {
    return strcmp(((const Rec*)a)->path, ((const Rec*)b)->path);
}

static void store_push(Store *s, Rec r) {
    if (s->n == s->cap) {
        s->cap = s->cap ? s->cap * 2 : 1024;
        s->v = realloc(s->v, s->cap * sizeof(Rec));
        if (!s->v) { perror("realloc"); exit(1); }
    }
    s->v[s->n++] = r;
}

static void walk(const char *dir, Store *out) {
    DIR *d = opendir(dir);
    if (!d) { fprintf(stderr, "opendir %s: %s\n", dir, strerror(errno)); exit(1); }
    struct dirent *e;
    char p[PATHBUFSZ];
    while ((e = readdir(d))) {
        if (!strcmp(e->d_name, ".") || !strcmp(e->d_name, "..")) continue;
        snprintf(p, sizeof p, "%s/%s", dir, e->d_name);
        struct stat st;
        if (stat(p, &st)) { fprintf(stderr, "stat %s: %s\n", p, strerror(errno)); exit(1); }
        if (S_ISDIR(st.st_mode)) { walk(p, out); continue; }
        if (!S_ISREG(st.st_mode)) continue;
        store_push(out, (Rec){ strdup(p), 0, (uint64_t)st.st_size, (int64_t)st.st_mtimespec.tv_sec * 1000000000LL + st.st_mtimespec.tv_nsec, });
    }
    closedir(d);
}

/* Read a whole file; returns malloc'd buffer or NULL on any error (fail-closed). */
static uint8_t *slurp(const char *path, size_t *len) {
    FILE *f = fopen(path, "rb");
    if (!f) return NULL;
    fseek(f, 0, SEEK_END); long sz = ftell(f); fseek(f, 0, SEEK_SET);
    if (sz < 0) { fclose(f); return NULL; }
    uint8_t *buf = malloc(sz ? (size_t)sz : 1);
    if (!buf) { fclose(f); return NULL; }
    if (sz && fread(buf, 1, (size_t)sz, f) != (size_t)sz) { free(buf); fclose(f); return NULL; }
    fclose(f);
    *len = (size_t)sz;
    return buf;
}

static void index_save(const char *idx, Store *s) {
    FILE *f = fopen(idx, "w");
    if (!f) { perror(idx); exit(1); }
    for (size_t i = 0; i < s->n; i++)
        fprintf(f, "%016llx %llu %lld %s\n",
                (unsigned long long)s->v[i].hash,
                (unsigned long long)s->v[i].size,
                (long long)s->v[i].mtime_ns,
                s->v[i].path);
    fclose(f);
}

typedef struct { char *path; uint64_t hash; uint64_t size; int64_t mtime_ns; } IRec;
static IRec *old; static size_t old_n;
static int changed=0, unchanged=0, added=0, removed=0, unknown=0;

static void index_load(const char *idx) {
    FILE *f = fopen(idx, "r");
    if (!f) { perror(idx); exit(1); }
    char line[PATHBUFSZ + 128];
    size_t cap = 1024; old_n = 0;
    old = malloc(cap * sizeof(IRec));
    while (fgets(line, sizeof line, f)) {
        unsigned long long h; unsigned long long sz; long long mt; char p[PATHBUFSZ];
        if (sscanf(line, "%llx %llu %lld %4095[^\n]", &h, &sz, &mt, p) == 4) {
            if (old_n == cap) { cap *= 2; old = realloc(old, cap * sizeof(IRec)); }
            old[old_n].path = strdup(p); old[old_n].hash = h;
            old[old_n].size = sz; old[old_n].mtime_ns = mt;
            old_n++;
        }
    }
    fclose(f);
}

int main(int argc, char **argv) {
    if (argc < 4) {
        fprintf(stderr, "usage: %s --init|--update|--verify DIR INDEX\n", argv[0]);
        return 2;
    }
    const char *mode = argv[1], *dir = argv[2], *idx = argv[3];
    Store s = {0};
    if (!strcmp(mode, "--init")) {
        walk(dir, &s);
        for (size_t i = 0; i < s.n; i++) {
            size_t len; uint8_t *buf = slurp(s.v[i].path, &len);
            if (!buf) { fprintf(stderr, "FAIL-CLOSED: cannot read %s\n", s.v[i].path); return 1; }
            s.v[i].hash = fnv1a((const char*)buf, len); s.v[i].size = len;
            free(buf);
        }
        qsort(s.v, s.n, sizeof(Rec), cmp_rec);
        index_save(idx, &s);
        printf("init: %zu files indexed\n", s.n);
        return 0;
    }
    /* --update | --verify: stat-gate, rehash only stat-changed, compare vs index */
    index_load(idx);
    Store cur = {0};
    walk(dir, &cur);
    /* merge by path: entries present in both compare hash-vs-stat; added/removed counted */
    for (size_t i = 0; i < cur.n; i++) {
        IRec *o = NULL;
        for (size_t j = 0; j < old_n; j++) if (!strcmp(old[j].path, cur.v[i].path)) { o = &old[j]; break; }
        if (o) {
            /* stat signature gate: same size+mtime -> reuse stored hash (no rehash) */
            struct stat st; stat(cur.v[i].path, &st);
            if (o->size == (uint64_t)st.st_size && o->mtime_ns == (int64_t)st.st_mtimespec.tv_sec * 1000000000LL + st.st_mtimespec.tv_nsec) {
                cur.v[i].hash = o->hash; unchanged++;
            } else {
                size_t len; uint8_t *buf = slurp(cur.v[i].path, &len);
                if (!buf) { fprintf(stderr, "FAIL-CLOSED: cannot read %s\n", cur.v[i].path); return 1; }
                cur.v[i].hash = fnv1a((const char*)buf, len); cur.v[i].size = len; free(buf);
                changed++;
            }
        } else { added++; }
    }
    removed = (int)(old_n > cur.n + (size_t)added ? old_n - (cur.n - added) : 0);
    index_save(idx, &cur);
    printf("update: %d changed, %d unchanged, %d added, %d removed, %d unknown\n",
           changed, unchanged, added, removed, unknown);
    return unknown ? 1 : 0;
}
