#!/usr/bin/env python3
# e_bdlgen_pred.py — hand-predicate the real hash-join probe's inner loop at
# the IR level (the d5-compiler1 "guard synthesis" stage, done by hand).
# Input: the canon .ll AFTER `opt --passes=instnamer` (all values named, so
# block surgery cannot break auto-numbering).
# Rewrites @probe_naive's 4-block inner chain walk
#   {header, body(load key, icmp), match(s+=val), latch(load nxt)}
# into the 2-block form {header, body-with-select} the BDL pass requires:
# body+match+latch are fused into one straight-line block, the val[e] load
# becomes unconditional (hoisted out of the guard) and the accumulation is
# predicated with a select. Deliberate semantic relaxation (unconditional
# load) that is exact on this workload (every chain index is a valid POOL
# entry; enforced by the sink gate).
# usage: e_bdlgen_pred.py in.ll out.ll
import re, sys

src = open(sys.argv[1]).read()
start = src.index("define internal void @probe_naive")
end = src.index("\ndefine", start)
fn = src[start:end]
lines = fn.split("\n")
V = r"[%\w.]+"  # value-name pattern

LBLDEF = r"[\w.$-]+"  # label text as defined ("bb16:")

def block_range(lbl):
    lbl = lbl.lstrip("%")
    s = None
    for i, l in enumerate(lines):
        if l.startswith(lbl + ":"):
            s = i
            break
    assert s is not None, f"block {lbl} not found"
    e = len(lines)
    for j in range(s + 1, len(lines)):
        if re.match(r"^[\w.$-]+:", lines[j]):
            e = j
            break
    return s, e

def index_of_br(s, e):
    for i in range(s, e):
        if lines[i].strip().startswith("br "):
            return i
    raise AssertionError("no br in block")

# --- locate the key-match icmp (two register operands; skips the sentinel
#     compare against the literal -1) -----------------------------------------
icmp_i = None
for i, l in enumerate(lines):
    m = re.match(rf"\s*(%\S+) = icmp eq i32 ({V}), ({V})$", l)
    if m and m.group(2).startswith("%") and m.group(3).startswith("%"):
        icmp_i = i
        cond = m.group(1)
        break
assert icmp_i is not None, "key-match icmp not found"
br_i = icmp_i + 1
m = re.match(r"\s*br i1 (" + V + r"), label (%?" + LBLDEF + r"), label (%?" + LBLDEF + r")$", lines[br_i])
assert m and m.group(1) == cond, "branch after key icmp not found"
match_lbl, latch_lbl = m.group(2), m.group(3)   # TRUE -> match, FALSE -> latch

# body block = the block containing the icmp
bs = None
for i in range(icmp_i, -1, -1):
    if re.match(r"^[\w.$-]+:", lines[i]):
        bs = i
        break
body_lbl = lines[bs].split(":")[0]

# --- match block: val load + sum add + br to latch --------------------------
ms, me = block_range(match_lbl)
mtext = "\n".join(lines[ms:me])
msum = re.search(rf"({V}) = add i32 ({V}), ({V})$", mtext, re.M)
assert msum, "match block sum-add not found"

# --- latch block: merge phi (consumes the match sum) ------------------------
ls_, le_ = block_range(latch_lbl)
phi_i = None
for i in range(ls_, le_):
    m = re.match(rf"\s*({V}) = phi i32 \[ ({V}), ({V}) \], \[ ({V}), ({V}) \]$", lines[i])
    if m:
        phi_i = i
        phi_name, phi_from_match, phi_from_body = m.group(1), m.group(2), m.group(4)
        break
assert phi_i is not None, "merge phi not found in latch"
assert phi_from_match == msum.group(1), "phi does not consume the match sum"

# --- fuse: body + match + latch into one block ------------------------------
#   delete body's conditional br (br_i) -> body flows into the fused block
#   delete match's label and its br
#   delete latch's label
#   replace the phi with a select on the key-match condition
del_idx = sorted([br_i, ms, index_of_br(ms, me), ls_], reverse=True)
for i in del_idx:
    del lines[i]
# replace the phi (re-locate it: its index shifted with the deletions)
for i, l in enumerate(lines):
    if l.lstrip().startswith(phi_name + " = phi"):
        lines[i] = f"  {phi_name} = select i1 {cond}, i32 {msum.group(1)}, i32 {phi_from_body}"
        break
else:
    raise AssertionError("phi not found after deletions")

text = "\n".join(lines)
# The latch block no longer exists: every reference to it now means the fused
# body block (its backedge incoming, etc.).
text = re.sub(rf"%(?={re.escape(latch_lbl.lstrip('%'))}\b)", "%", text) if False else \
       text.replace(f"%{latch_lbl.lstrip('%')}", f"%{body_lbl}")
out = src[:start] + text + src[end:]
open(sys.argv[2], "w").write(out)
print(f"e_bdlgen_pred: fused {body_lbl}+{match_lbl}+{latch_lbl}, "
      f"phi {phi_name} -> select", file=sys.stderr)
