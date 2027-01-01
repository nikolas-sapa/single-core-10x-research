#!/usr/bin/env python3
"""Desugar top-level `&&` in while/for loop conditions into if-break form.

Workaround for a cgeist (Polygeist 26eb428) crash on this host:
MLIRScanner loop-condition lowering segfaults (rc 139) when a while/for
condition contains a top-level `&&`. Minimal reproducers verified:
    while (n < x && x > 0)  -> SIGSEGV
    for (; i < n && n > 0;) -> SIGSEGV
    while (a || b)          -> OK
    do {} while (a && b)    -> OK
    if (a && b)             -> OK

Desugaring is semantics-preserving:
  while (A && B) BODY   ->  while (A) { if (!(B)) break; BODY }
  for (i; A&&B; inc)    ->  for (i; A; inc) { if (!(B)) break; BODY }
(continue still jumps to the condition recheck / inc, exactly as the full
original condition was rechecked.) Loop structure (count, kind, nesting)
is preserved, so the census is unaffected by the rewrite.
"""
import sys


def find_matching(s, i, open_ch, close_ch):
    """Index of matching close bracket starting at s[i]==open_ch; skips strings."""
    depth = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c in ('"', "'"):
            q = c
            i += 1
            while i < n and s[i] != q:
                if s[i] == '\\':
                    i += 1
                i += 1
        elif c == open_ch:
            depth += 1
        elif c == close_ch:
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def top_level_ops(cond):
    """Return (has_top_level_or, first_top_level_and_index) in cond."""
    depth = 0
    has_or = False
    first_and = -1
    i = 0
    n = len(cond)
    while i < n:
        c = cond[i]
        if c in ('"', "'"):
            q = c
            i += 1
            while i < n and cond[i] != q:
                if cond[i] == '\\':
                    i += 1
                i += 1
            i += 1
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif depth == 0:
            if cond.startswith('&&', i):
                if first_and < 0:
                    first_and = i
                i += 2
                continue
            if cond.startswith('||', i):
                has_or = True
                i += 2
                continue
        i += 1
    return has_or, first_and


def find_body_end(s, i):
    """Given index just after a loop header's ')', return (start, end, braced)."""
    n = len(s)
    j = i
    while j < n and s[j] in ' \t\r\n':
        j += 1
    if j < n and s[j] == '{':
        end = find_matching(s, j, '{', '}')
        return j, end + 1, True
    depth = 0
    k = j
    while k < n:
        c = s[k]
        if c in ('"', "'"):
            q = c
            k += 1
            while k < n and s[k] != q:
                if s[k] == '\\':
                    k += 1
                k += 1
        elif c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == ';' and depth == 0:
            return j, k + 1, False
        k += 1
    return -1, -1, False


def desugar(text):
    """Desugar top-level && in while/for conditions. Returns (new_text, count)."""
    out = []
    pos = 0
    n = len(text)
    count = 0
    while pos < n:
        idx_w = text.find('while', pos)
        idx_f = text.find('for', pos)
        cands = [x for x in (idx_w, idx_f) if x >= 0]
        if not cands:
            out.append(text[pos:])
            break
        start = min(cands)
        kw = 'while' if start == idx_w else 'for'
        after = start + len(kw)
        before_ok = start == 0 or not (text[start - 1].isalnum() or text[start - 1] == '_')
        after_ok = after < n and not (text[after].isalnum() or text[after] == '_')
        if not (before_ok and after_ok):
            out.append(text[pos:start + len(kw)])
            pos = start + len(kw)
            continue
        if kw == 'while':
            k = start - 1
            while k >= 0 and text[k] in ' \t\r\n':
                k -= 1
            if k >= 0 and text[k] == '}':
                # do-while's while: leave untouched
                out.append(text[pos:after])
                pos = after
                continue
        p = text.find('(', start)
        if p == -1 or p - start > 200:
            out.append(text[pos:after])
            pos = after
            continue
        p_end = find_matching(text, p, '(', ')')
        if p_end < 0:
            out.append(text[pos:])
            break
        cond = text[p + 1:p_end]
        if kw == 'for':
            semis = []
            depth = 0
            i = 0
            in_str = False
            while i < len(cond):
                c = cond[i]
                if in_str:
                    if c == '\\':
                        i += 1
                    elif c == '"':
                        in_str = False
                elif c == '"':
                    in_str = True
                elif c in '([{':
                    depth += 1
                elif c in ')]':
                    depth -= 1
                elif c == ';' and depth == 0:
                    semis.append(i)
                i += 1
            if len(semis) >= 2:
                init = cond[:semis[0]]
                cnd = cond[semis[0] + 1:semis[1]]
                inc = cond[semis[1] + 1:]
            else:
                init, cnd, inc = cond, '', ''
            has_or, ai = top_level_ops(cnd)
            if ai >= 0 and not has_or:
                A = cnd[:ai].strip()
                B = cnd[ai + 2:].strip()
                bs, be, braced = find_body_end(text, p_end + 1)
                if bs >= 0:
                    body = text[bs:be]
                    if braced:
                        newbody = '{ if (!(' + B + ')) { break; } ' + body[1:-1] + ' }'
                    else:
                        newbody = '{ if (!(' + B + ')) { break; } ' + body + ' }'
                    out.append(text[pos:start])
                    out.append('for (' + init + ';' + A + ';' + inc + ') ' + newbody)
                    count += 1
                    pos = be
                    continue
        else:
            has_or, ai = top_level_ops(cond)
            if ai >= 0 and not has_or:
                A = cond[:ai].strip()
                B = cond[ai + 2:].strip()
                bs, be, braced = find_body_end(text, p_end + 1)
                if bs >= 0:
                    body = text[bs:be]
                    if braced:
                        newbody = '{ if (!(' + B + ')) { break; } ' + body[1:-1] + ' }'
                    else:
                        newbody = '{ if (!(' + B + ')) { break; } ' + body + ' }'
                    out.append(text[pos:start])
                    out.append('while (' + A + ') ' + newbody)
                    count += 1
                    pos = be
                    continue
        out.append(text[pos:after])
        pos = after
    return ''.join(out), count


if __name__ == '__main__':
    src = open(sys.argv[1]).read()
    new, cnt = desugar(src)
    open(sys.argv[2], 'w').write(new)
    print(f'desugared {cnt} loop conditions', file=sys.stderr)
