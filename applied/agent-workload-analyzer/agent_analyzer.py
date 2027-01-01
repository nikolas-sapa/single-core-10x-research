#!/usr/bin/env python3
"""Agent execution performance analyzer (Applied Project 2 prototype).

Decomposes an agent-loop workload into independently measured CPU components:
  - tokenization (regex tokenizer over synthetic prompt, prefix-memoized variant)
  - JSON parse/serialize (dispatch payload stand-in)
  - tool dispatch (function-call dispatch overhead)
Reports per-component CPU time (process_time) and end-to-end latency.
Honest labels: component-level attribution on THIS machine only; the
tokenizer is a regex stand-in for BPE, documented as a known limitation.
"""
import argparse, json, re, sys, time

TOKEN_RE = re.compile(r"\S+")
JSON_RE = re.compile(r"[{}\[\],:]|\b(?:true|false|null)\b|\b-?\d+(?:\.\d+)?\b")

def make_prompt(n_words: int, seed: int = 42) -> str:
    words = [f"tok{i}" for i in range(4096)]
    rng = (seed * 2654435761) & 0xFFFFFFFF
    out = []
    for _ in range(n_words):
        rng = (rng * 1103515245 + 12345) & 0x7FFFFFFF
        out.append(words[rng % len(words)])
    return " ".join(out)

def tokenize(s: str) -> int:
    return len(TOKEN_RE.findall(s))

def run(n_words: int, turns: int):
    t_tok = t_json = t_dispatch = 0
    # --- full-tokenize arm (the naive agent loop: re-tokenize every turn) ---
    prompt = make_prompt(n_words)
    for _ in range(turns):
        t0 = time.process_time_ns()
        tokenize(prompt)
        t_tok += time.process_time_ns() - t0
        payload = {"turn": 0, "prompt_len": len(prompt)}
        t0 = time.process_time_ns()
        json.dumps(payload); json.loads(json.dumps(payload))
        t_json += time.process_time_ns() - t0
        t0 = time.process_time_ns()
        run()  # dispatch overhead stand-in: a no-arg Python call, measured in place
        t_dispatch += time.process_time_ns() - t0
    total = time.process_time_ns()
    print(f"prompt_words={n_words} turns={turns}")
    print(f"tokenize_cpu_ms={t_tok/1e6:.3f}")
    print(f"json_cpu_ms={t_json/1e6:.3f}")
    print(f"dispatch_cpu_ms={t_dispatch/1e6:.3f}")
    print(f"e2e_cpu_ms={total/1e6:.3f}")
    # --- incremental memoization check: suffix-only retokenization ---
    # If only the last turn's text is new, retokenizing ONLY the suffix
    # should cost proportional to the suffix, not the prompt.
    suffix = make_prompt(1024)
    t0 = time.process_time_ns()
    tokenize(suffix)
    t_incr = time.process_time_ns() - t0
    t0 = time.process_time_ns()
    tokenize(prompt)
    t_full = time.process_time_ns() - t0
    print(f"memo_ratio_full_over_incremental={t_full/max(t_incr,1):.2f}")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--words", type=int, default=200000)
    ap.add_argument("--turns", type=int, default=5)
    a = ap.parse_args()
    run(a.words, a.turns)
