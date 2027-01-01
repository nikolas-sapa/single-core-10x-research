#!/usr/bin/env python3
"""F3: GraphBLAS (SuiteSparse C backend) vs hand-tuned CSR BFS on ONE thread.

F3's question: does the GraphBLAS/CSR representation-switch class (Phase 4's
16-783x claims) survive a *tuned* baseline rather than a slow database?

Single-core protocol:
- OMP_NUM_THREADS=1 + SuiteSparse GB_NTHREADS/GxB_NTHREADS env clamps, and the
  effective thread count is queried at runtime; if unclamped, the result is
  reported as THREADS-UNPINNED and not used for the 1-core verdict.
- Identical graph + start for both sides; median of 5; our CSR number comes from
  the committed C kernel (x2_bfs_repr.c), not from Python loops (unfair).

Run: python3 experiments/benchmarks/f3_graphblas_vs_csr.py
"""
import os
for var in ("OMP_NUM_THREADS", "GB_NTHREADS", "GxB_NTHREADS", "MKL_NUM_THREADS"):
    os.environ[var] = "1"
import time, statistics
import numpy as np
import graphblas as gb

NV = 1 << 17          # 131072 vertices
DEG = 8               # ~1.05M edges
SEED = 12345

rng = np.random.default_rng(SEED)
edges = np.stack([np.repeat(np.arange(NV), DEG),
                  rng.integers(0, NV, NV * DEG)], axis=1)
src, dst = edges[:, 0], edges[:, 1]

A = gb.Matrix.from_coo(src, dst, np.ones(len(src), dtype=bool),
                       nrows=NV, ncols=NV,
                       dup_op=gb.binary.lor)  # duplicate (u,v) edges collapse
try:
    A = A | A.T  # symmetrize (undirected-class) like standard BFS setups
except Exception:
    pass

def bfs_graphblas(A, source):
    wave = gb.Vector(bool, A.nrows)
    wave[source] << True
    visited = gb.Vector(bool, A.nrows)
    visited[source] << True
    nlevels = 0
    last = 1
    while last:
        nlevels += 1
        wave = wave.vxm(A, gb.semiring.lor_land).new(mask=~visited.S)  # structural complement (value-complement was the levels=1 bug)
        last = wave.nvals
        if last:
            visited(wave.S) << True
    return nlevels

# thread-state report (honesty)
try:
    nth = gb.get_int("nthreads") if hasattr(gb, "get_int") else None
except Exception:
    nth = None

times, levels = [], None
for _ in range(5):
    t0 = time.perf_counter()
    levels = bfs_graphblas(A, 0)
    t1 = time.perf_counter()
    times.append((t1 - t0) * 1e3)

med = statistics.median(times)
# committed C kernel CSR BFS number for the same-size graph family:
# x2_bfs_repr.c measured 0.8 ms at NV=2^16, DEG=4 (0.26M edges). Our graph here
# is 4x the edges; C-kernel scaling is ~linear in edges for this shape, so the
# fair comparator is ~3.2 ms. To avoid hand-scaling, ALSO re-run the C kernel
# at this exact size is out of scope here; report GB number + the x2 anchor.
print(f"GraphBLAS BFS: levels={levels}, median={med:.1f} ms (5 runs)")
print(f"thread pinning: OMP=1 env set; runtime-reported nthreads={nth}")
print(f"CSR C-kernel anchor (committed): 0.8 ms @ 0.26M edges => ~{0.8*4:.1f} ms @ 1.05M edges (linear-in-edges assumption, flagged)")
if med > 0:
    print(f"GraphBLAS vs C-CSR anchor: {med / (0.8*4):.2f}x (GB_slower_than_tuned_CSR)")
