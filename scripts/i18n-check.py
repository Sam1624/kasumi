#!/usr/bin/env python3
"""Check translation files in i18n/ against the strings used in the QML code.

    scripts/i18n-check.py            report missing / unused / untranslated keys
    scripts/i18n-check.py --fix      also add missing keys to every language
                                     (copied from en.json) and sort all files

en.json is the reference language. A key counts as "used" when it appears as a
string literal in the QML sources; dynamic keys built from a prefix
("binds.action." + id) mark the whole prefix as used.
Exit code is 1 when a key used in code is missing from en.json.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
I18N = ROOT / "i18n"
REFERENCE = "en"


def flatten(obj, prefix=""):
    out = {}
    for k, v in obj.items():
        if k == "_meta":
            continue
        key = f"{prefix}.{k}" if prefix else k
        if isinstance(v, dict):
            out.update(flatten(v, key))
        else:
            out[key] = v
    return out


def nest(flat, meta):
    tree = {"_meta": meta}
    for key in sorted(flat):
        node = tree
        *parents, leaf = key.split(".")
        for p in parents:
            node = node.setdefault(p, {})
        node[leaf] = flat[key]
    return tree


def placeholders(value):
    text = " ".join(value) if isinstance(value, list) else str(value)
    return set(re.findall(r"\{(\w+)\}", text))


def tr_spans(src):
    for m in re.finditer(r"I18n\.tr\(", src):
        depth, i, quote = 1, m.end(), None
        while i < len(src) and depth:
            c = src[i]
            if quote:
                if c == "\\":
                    i += 1
                elif c == quote:
                    quote = None
            elif c in "\"'":
                quote = c
            elif c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
            i += 1
        yield src[m.end():i - 1]


def qml_usage():
    keys, prefixes, literals = set(), set(), set()
    for f in ROOT.rglob("*.qml"):
        rel = f.relative_to(ROOT).parts
        if ".claude" in rel or ".git" in rel:
            continue
        src = f.read_text(encoding="utf-8")
        prefixes.update(re.findall(r'"([\w.]+\.)"\s*\+', src))
        literals.update(re.findall(r'"([\w.]+)"', src))
        for span in tr_spans(src):
            keys.update(re.findall(r'(?<!\[)"([A-Za-z]\w*(?:\.\w+)+)"(?!\s*\+)', span))
    return keys, prefixes, literals


def main():
    fix = "--fix" in sys.argv
    files = {p.stem: p for p in sorted(I18N.glob("*.json"))}
    data = {code: json.loads(p.read_text(encoding="utf-8")) for code, p in files.items()}
    flat = {code: flatten(d) for code, d in data.items()}
    ref = flat[REFERENCE]

    keys, prefixes, literals = qml_usage()
    is_used = lambda k: k in keys or k in literals or any(k.startswith(p) for p in prefixes)

    status = 0
    missing_ref = sorted(k for k in keys if k not in ref)
    if missing_ref:
        status = 1
        print(f"Used in code but missing from {REFERENCE}.json:")
        for k in missing_ref:
            print(f"  {k}")

    unused = sorted(k for k in ref if not is_used(k))
    if unused:
        print(f"\nIn {REFERENCE}.json but not found in code (maybe unused):")
        for k in unused:
            print(f"  {k}")

    for code, table in flat.items():
        if code == REFERENCE:
            continue
        missing = sorted(set(ref) - set(table))
        extra = sorted(set(table) - set(ref))
        broken = sorted(k for k in table if k in ref and placeholders(table[k]) != placeholders(ref[k]))
        same = sorted(k for k in table if k in ref and table[k] == ref[k] and re.search(r"[A-Za-z]{3}", str(ref[k])))
        meta = data[code].get("_meta", {})
        print(f"\n[{code}] {meta.get('name', code)}: {len(table)}/{len(ref)} keys")
        for title, keys in (("missing", missing), ("not in reference", extra), ("placeholders differ", broken), ("same as English", same)):
            if keys:
                print(f"  {title}: " + ", ".join(keys))
        if fix:
            for k in missing:
                table[k] = ref[k]

    if fix:
        for code, path in files.items():
            path.write_text(json.dumps(nest(flat[code], data[code].get("_meta", {})), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("\nFiles sorted; missing keys copied from English.")
    return status


if __name__ == "__main__":
    sys.exit(main())
