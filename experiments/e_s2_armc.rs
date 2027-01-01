// e_s2_armc.rs — P7-X-S2 Arm C: generic demand-driven DDG (adapton-rs 0.4.1,
// the living Adapton lineage) encoding of incremental BFS distance maintenance.
//
// Encoding (per-level memoized traversal over tracked edge cells — the finest
// acyclic demand-driven encoding of BFS-under-decreases; see report §C):
//   - one tracked Cell<(bool,u32)> per edge (alive, dst) — edits are puts
//   - one tracked Cell<i64> per vertex (hop distance, -1 unreached)
//   - one memo thunk per level: args (level, frontier: Vec<i64>); reads the
//     frontier's edge cells and the dist cells (min-check), puts improvements,
//     returns the next frontier and forces the next level (recursion drives
//     the whole chain from one top-level force per epoch).
// Exactness: decrease direction (insertions) only. The increase direction
// (deletions) is structurally unsupported by one-way puts (dist never rises);
// mode=del runs the full mixed stream and DEMONSTRATES the failure via the
// fail-closed oracle gate (documented in the report, not timed).
//
// Same deterministic graph/edit stream as the C arms (xorshift64*, same seed
// formula). Scaled design point: NV=2e5, NE=1e6 (see report for scale).
// usage: e_s2_armc --ratio 0..4 --rep R [--mode dec|del] [--epochs N]
// stdout: e_s2c,9,time,C,<ridx>,<edits>,<rep>,0,<cpu_ns>,0,<sink>,<reached>,<epochs>

use adapton_rs as ae;
use std::cell::RefCell;
use std::time::Instant;

const NV: usize = 200_000;
const DEG: usize = 5;
const NE: usize = NV * DEG; // 1,000,000
const POOL0: usize = 40_000;
const SRC: usize = 0;
const RATIO_EDITS: [usize; 5] = [10_000, 1_000, 100, 10, 1]; // rho*NE: 1e-2..1e-6

struct G {
    orow: Vec<i64>,
    ecell: Vec<ae::Cell<(bool, u32)>>, // (alive, dst) tracked
    dcell: Vec<ae::Cell<i64>>,         // dist tracked
    ocol: Vec<u32>,                    // plain mirror (oracle + edits)
    ealive: Vec<bool>,                 // plain mirror (oracle + edits)
    pool: Vec<usize>,
}

thread_local! {
    static G: RefCell<Option<G>> = const { RefCell::new(None) };
}
fn with_g<R>(f: impl FnOnce(&G) -> R) -> R {
    G.with(|g| f(g.borrow().as_ref().unwrap()))
}
fn with_g_mut<R>(f: impl FnOnce(&mut G) -> R) -> R {
    G.with(|g| f(g.borrow_mut().as_mut().unwrap()))
}

fn xorshift(rs: &mut u64) -> u64 {
    *rs ^= *rs << 13; *rs ^= *rs >> 7; *rs ^= *rs << 17;
    rs.wrapping_mul(0x2545F4914F6CDD1D)
}

fn level_fn(args: &(u64, Vec<i64>)) -> Vec<i64> {
    let (level, frontier) = args;
    let nd = (level + 1) as i64;
    let mut next: Vec<i64> = Vec::new();
    let mut seen: std::collections::HashSet<u32> = std::collections::HashSet::new();
    with_g(|g| {
        for &v in frontier.iter() {
            let r0 = g.orow[v as usize];
            let r1 = g.orow[v as usize + 1];
            for j in r0..r1 {
                let (alive, dst) = ae::get(&g.ecell[j as usize]);
                if alive {
                    let dv = ae::get(&g.dcell[dst as usize]);
                    // full-membership result: ties are membership too (the put
                    // itself is a no-op on an equal value); run-local dedup.
                    if dv < 0 || nd <= dv {
                        ae::put(&g.dcell[dst as usize], nd);
                        if seen.insert(dst) { next.push(dst as i64); }
                    }
                }
            }
        }
    });
    if !next.is_empty() {
        let nm = ae::Symbol::nat(3_000_000_000_000 + level + 1);
        let _ = ae::memo(nm, level_fn, (level + 1, next.clone()));
    }
    next
}

fn oracle(g: &G, dist2: &mut [i64], f1: &mut Vec<i64>, f2: &mut Vec<i64>) {
    for d in dist2.iter_mut() { *d = -1; }
    f1.clear(); f2.clear();
    let mut n1 = 1usize; let mut level: i64 = 0;
    dist2[SRC] = 0; f1.push(SRC as i64);
    while n1 > 0 {
        let mut n2 = 0usize; level += 1;
        f2.clear();
        for k in 0..n1 {
            let v = f1[k] as usize;
            for j in g.orow[v]..g.orow[v + 1] {
                let dst = g.ocol[j as usize] as usize;
                if g.ealive[j as usize] && dist2[dst] == -1 {
                    dist2[dst] = level; f2.push(dst as i64); n2 += 1;
                }
            }
        }
        std::mem::swap(f1, f2);
        n1 = n2;
    }
}

fn sink_fold(g: &G) -> (u64, i64) {
    let mut s: u64 = 0; let mut cnt: i64 = 0;
    for v in 0..NV {
        if let Some(dv) = ae::peek(&g.dcell[v]) {
            if dv >= 0 { s += (dv + 1) as u64; cnt += 1; }
        }
    }
    (s, cnt)
}

fn main() {
    let mut args = std::env::args().skip(1);
    let mut ridx: i32 = 2; let mut rep: i32 = 0; let mut mode = "dec".to_string(); let mut epochs = 40usize; let mut verify = 1usize;
    while let Some(a) = args.next() {
        match a.as_str() {
            "--ratio" => ridx = args.next().unwrap().parse().unwrap(),
            "--rep" => rep = args.next().unwrap().parse().unwrap(),
            "--mode" => mode = args.next().unwrap(),
            "--epochs" => epochs = args.next().unwrap().parse().unwrap(),
            "--verify" => verify = args.next().unwrap().parse().unwrap(),
            _ => panic!("bad arg"),
        }
    }
    let edits = RATIO_EDITS[ridx as usize];
    let seed: u64 = 0x525032D5E10C0FF
        ^ 0x9E3779B97F4A7C15u64.wrapping_mul((rep as u64) + 1)
        ^ 0xBF58476D1CE4E5B9u64.wrapping_mul((ridx as u64) + 1);

    ae::set_mode(ae::Mode::Performance);

    // build graph: same generator constants as the C harness (src = e/DEG, dst = rng%NV)
    let mut rs = seed;
    let mut orow = vec![0i64; NV + 1];
    let mut ocol = vec![0u32; NE];
    let mut ealive = vec![true; NE];
    for e in 0..NE { ocol[e] = (xorshift(&mut rs) % NV as u64) as u32; }
    for v in 0..=NV { orow[v] = (DEG * v) as i64; }

    ae::reset();
    let mut ecell = Vec::with_capacity(NE);
    for e in 0..NE {
        let nm = ae::Symbol::nat(1_000_000_000_000 + e as u64);
        ecell.push(ae::cell(nm, (ealive[e], ocol[e])));
    }
    let mut dcell = Vec::with_capacity(NV);
    for v in 0..NV {
        let nm = ae::Symbol::nat(2_000_000_000_000 + v as u64);
        dcell.push(ae::cell(nm, -1i64));
    }
    ae::put(&dcell[SRC], 0);

    // pre-deleted pool (uniform src spread, same rule as the C harness)
    let mut pool = Vec::with_capacity(POOL0 + edits * epochs + 64);
    for i in 0..POOL0 {
        let e = i * (NE / POOL0);
        ealive[e] = false;
        ae::put(&ecell[e], (false, ocol[e]));
        pool.push(e);
    }

    G.with(|g| *g.borrow_mut() = Some(G { orow, ecell, dcell, ocol, ealive, pool }));

    let mut sink: u64 = 0; let mut reached: i64 = 0;
    let mut verify_fail = false;
    let mut dist2 = vec![-1i64; NV];
    let (mut f1, mut f2) = (Vec::with_capacity(NV), Vec::with_capacity(NV));

    // initial traversal = DDG construction (first force of the chain)
    let nm0 = ae::Symbol::nat(3_000_000_000_000);
    let _ = ae::memo(nm0, level_fn, (0u64, vec![SRC as i64]));
    let cpu0 = Instant::now();   // timed region: epochs only (construction untimed)

    // initial-state gate (verify passes only; isolates construction from propagation)
    if verify == 1 { with_g(|g| {
        oracle(g, &mut dist2, &mut f1, &mut f2);
        let mut bad = 0;
        for v in 0..NV {
            let dv = ae::peek(&g.dcell[v]).unwrap();
            if dv != dist2[v] { if bad < 5 { eprintln!("INIT-MISMATCH v={} got={} want={}", v, dv, dist2[v]); } bad += 1; }
        }
        eprintln!("INIT bad={} of {}", bad, NV);
    }); }
    for ep in 0..epochs {
        // apply edits as tracked puts (dec: insertions only; del: mixed stream)
        let n_ins = if mode == "dec" { edits } else { edits / 2 };
        let n_del = if mode == "dec" { 0 } else { edits - edits / 2 };
        for _ in 0..n_ins {
            let (e, v) = with_g_mut(|g| {
                let idx = (xorshift(&mut rs) as usize) % g.pool.len();
                let e = g.pool.swap_remove(idx);
                let v = (xorshift(&mut rs) % NV as u64) as u32;
                g.ocol[e] = v; g.ealive[e] = true;
                (e, v)
            });
            with_g(|g| ae::put(&g.ecell[e], (true, v)));
        }
        for _ in 0..n_del {
            let e = with_g_mut(|g| {
                let mut e;
                loop {
                    e = (xorshift(&mut rs) % NE as u64) as usize;
                    if g.ealive[e] { break; }
                }
                g.ealive[e] = false;
                g.pool.push(e);
                e
            });
            with_g(|g| ae::put(&g.ecell[e], (false, g.ocol[e])));
        }
        // one force of the chain: change propagation for this epoch
        let nm0 = ae::Symbol::nat(3_000_000_000_000);
        let _ = ae::force(&ae::thunk_at::<Vec<i64>>(nm0));

        // fail-closed oracle gate, every epoch (verify passes only)
        with_g(|g| {
            if verify == 1 {
                oracle(g, &mut dist2, &mut f1, &mut f2);
                for v in 0..NV {
                    let dv = ae::peek(&g.dcell[v]).unwrap();
                    if dv != dist2[v] {
                        eprintln!("MISMATCH ep={} v={} got={} want={}", ep, v, dv, dist2[v]);
                        verify_fail = true;
                        break;
                    }
                }
            }
            let (s, c) = sink_fold(g);
            sink = sink.wrapping_mul(1000003).wrapping_add(s)
                .wrapping_add((c as u64).wrapping_mul(0x9E3779B97F4A7C15));
            reached = c;
        });
        if verify_fail {
            eprintln!("FAIL: epoch {} oracle mismatch arm=C mode={}", ep, mode);
            std::process::exit(1);
        }
        if verify == 1 { eprintln!("verify ok ep={} arm=C ratio={} rep={}", ep, ridx, rep); }
    }

    let cpu_ns = cpu0.elapsed().as_nanos() as u64;
    println!("e_s2c,9,time,C,{},{},{},0,{},0,{},{},{}",
             ridx, edits, rep, cpu_ns, sink, reached, epochs);
}
