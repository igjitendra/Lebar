#!/usr/bin/env python3
"""One-time (re-runnable) codemod: `hindi ? 'हिंदी' : 'English'` -> `t('हिंदी', 'English')`.

Only rewrites ternaries whose two branches are pure string-literal groups
(adjacent Dart string literals, optionally in parentheses) and whose next token
ends the expression (, ; ) ] }). Interpolated strings get a template key:
    hindi ? '$n दिन' : '$n days'  ->  t('$n दिन', '$n days', '{0} days', [n])

Usage:
    python3 tool/i18n/convert_ternaries.py FILE [--receiver strings] [--cond 'strings.hindi']
    python3 tool/i18n/convert_ternaries.py --dump-keys lib/core/i18n/app_strings.dart > keys.json
"""
from __future__ import annotations

import json
import re
import sys


def scan_string(src: str, i: int) -> int:
    """Return index just past the Dart string literal starting at i (quote or r-prefix)."""
    raw = False
    if src[i] == "r":
        raw = True
        i += 1
    q = src[i]
    triple = src.startswith(q * 3, i)
    end_q = q * 3 if triple else q
    i += 3 if triple else 1
    while i < len(src):
        if not raw and src[i] == "\\":
            i += 2
            continue
        if src.startswith(end_q, i):
            return i + len(end_q)
        if not raw and src.startswith("${", i):
            i = scan_braces(src, i + 1)
            continue
        if not triple and src[i] == "\n":
            raise ValueError("newline in string")
        i += 1
    raise ValueError("unterminated string")


def scan_braces(src: str, i: int) -> int:
    """src[i] == '{'; return index past matching '}' (handles nested strings)."""
    depth = 0
    while i < len(src):
        c = src[i]
        if c in "'\"" or (c == "r" and i + 1 < len(src) and src[i + 1] in "'\""):
            i = scan_string(src, i)
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError("unbalanced braces")


def skip_ws(src: str, i: int) -> int:
    while i < len(src):
        if src[i].isspace():
            i += 1
        elif src.startswith("//", i):
            while i < len(src) and src[i] != "\n":
                i += 1
        else:
            break
    return i


def is_str_start(src: str, i: int) -> bool:
    return i < len(src) and (src[i] in "'\"" or (src[i] == "r" and i + 1 < len(src) and src[i + 1] in "'\""))


def scan_group(src: str, i: int):
    """Adjacent string literals, optionally wrapped in parens. Returns (start, end, [literal spans]) or None."""
    i = skip_ws(src, i)
    paren = False
    if i < len(src) and src[i] == "(":
        j = skip_ws(src, i + 1)
        if is_str_start(src, j):
            paren = True
            start = i
            i = j
        else:
            return None
    else:
        start = i
    if not is_str_start(src, i):
        return None
    spans = []
    while is_str_start(src, i):
        e = scan_string(src, i)
        spans.append((i, e))
        i = skip_ws(src, e)
    if paren:
        if i < len(src) and src[i] == ")":
            i += 1
        else:
            return None
    end = i
    return start, end, spans


INTERP = re.compile(r"\$\{|\$([A-Za-z_][A-Za-z0-9_]*)")


def literal_template(src: str, spans):
    """Build (runtime-text-template, [arg expressions]) from literal spans."""
    out, args = [], []
    for s, e in spans:
        raw = src[s] == "r"
        body_start = s + (1 if raw else 0)
        q = src[body_start]
        triple = src.startswith(q * 3, body_start)
        ql = 3 if triple else 1
        body = src[body_start + ql : e - ql]
        if raw:
            out.append(body)
            continue
        k = 0
        while k < len(body):
            c = body[k]
            if c == "\\":
                nxt = body[k + 1]
                out.append({"n": "\n", "t": "\t", "'": "'", '"': '"', "\\": "\\", "$": "$"}.get(nxt, nxt))
                k += 2
                continue
            if body.startswith("${", k):
                end = scan_braces(body, k + 1)
                args.append(body[k + 2 : end - 1].strip())
                out.append("{%d}" % (len(args) - 1))
                k = end
                continue
            if c == "$":
                m = re.match(r"\$([A-Za-z_][A-Za-z0-9_]*)", body[k:])
                if m:
                    args.append(m.group(1))
                    out.append("{%d}" % (len(args) - 1))
                    k += len(m.group(0))
                    continue
            out.append(c)
            k += 1
    return "".join(out), args


def dart_quote(text: str) -> str:
    return "'" + text.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$").replace("\n", "\\n") + "'"


def convert(src: str, cond: str = "hindi", receiver: str = "", collect=None) -> tuple[str, int]:
    pat = re.compile(r"(?<![\w.])" + re.escape(cond) + r"\s*\?" if "." not in cond else re.escape(cond) + r"\s*\?")
    out = []
    pos = 0
    count = 0
    for m in pat.finditer(src):
        if m.start() < pos:
            continue
        # skip matches inside comments
        line_start = src.rfind("\n", 0, m.start()) + 1
        if "//" in src[line_start : m.start()]:
            continue
        g1 = scan_group(src, m.end())
        if not g1:
            continue
        j = skip_ws(src, g1[1])
        if j >= len(src) or src[j] != ":":
            continue
        g2 = scan_group(src, j + 1)
        if not g2:
            continue
        k = skip_ws(src, g2[1])
        if k < len(src) and src[k] not in ",;)]}":
            continue
        hi_src = src[g1[0] : g1[1]].strip()
        en_src = src[g2[0] : g2[1]].strip()
        tmpl, args = literal_template(src, g2[2])
        hi_tmpl, _ = literal_template(src, g1[2])
        fn = (receiver + ".t") if receiver else "t"
        if args:
            call = f"{fn}({hi_src}, {en_src}, {dart_quote(tmpl)}, [{', '.join(args)}])"
        else:
            call = f"{fn}({hi_src}, {en_src})"
        if collect is not None:
            collect.append({"key": tmpl, "hi": hi_tmpl})
        out.append(src[pos : m.start()])
        out.append(call)
        pos = g2[1]
        count += 1
    out.append(src[pos:])
    return "".join(out), count


def main() -> None:
    args = sys.argv[1:]
    if args and args[0] == "--dump-keys":
        src = open(args[1], encoding="utf-8").read()
        found = []
        for m in re.finditer(r"\bt\(", src):
            pass
        # keys are dumped from the converted source by re-parsing t( calls
        keys = dump_keys(src)
        json.dump(keys, sys.stdout, ensure_ascii=False, indent=1)
        return
    path = args[0]
    receiver = ""
    cond = "hindi"
    if "--receiver" in args:
        receiver = args[args.index("--receiver") + 1]
    if "--cond" in args:
        cond = args[args.index("--cond") + 1]
    src = open(path, encoding="utf-8").read()
    new, n = convert(src, cond=cond, receiver=receiver)
    open(path, "w", encoding="utf-8").write(new)
    print(f"{path}: {n} ternaries converted")


def dump_keys(src: str):
    """Find t(HI, EN[, 'tmpl', [...]]) calls and return [{key, hi}] in order (unique)."""
    res, seen = [], set()
    for m in re.finditer(r"(?<![\w.])(?:\w+\.)*t\(", src):
        i = m.end()
        try:
            g1 = scan_group(src, i)
            if not g1:
                continue
            j = skip_ws(src, g1[1])
            if src[j] != ",":
                continue
            g2 = scan_group(src, j + 1)
            if not g2:
                continue
            k = skip_ws(src, g2[1])
            tmpl, _ = literal_template(src, g2[2])
            hi, _ = literal_template(src, g1[2])
            if src[k] == ",":
                g3 = scan_group(src, k + 1)
                if g3:
                    tmpl, _ = literal_template(src, g3[2])
        except (ValueError, IndexError):
            continue
        if tmpl not in seen:
            seen.add(tmpl)
            res.append({"key": tmpl, "hi": hi})
    return res


if __name__ == "__main__":
    main()
