#!/usr/bin/env python3
"""Collects every t(hi, en[, key, args]) text in lib/ into tool/i18n/keys.json.

Run after adding or changing UI text, then translate the new keys:
    python3 tool/i18n/extract_keys.py
    python3 tool/i18n/gen_translations.py --missing bn   # list untranslated keys
"""
import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import convert_ternaries as c  # noqa: E402

keys, seen = [], set()
for f in sorted((ROOT / "lib").rglob("*.dart")):
    if f.name.endswith(".g.dart"):
        continue
    src = f.read_text(encoding="utf-8")
    if "t(" not in src:
        continue
    for k in c.dump_keys(src):
        if k["key"] not in seen:
            seen.add(k["key"])
            k["file"] = f.name
            keys.append(k)
(HERE / "keys.json").write_text(json.dumps(keys, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print(f"{len(keys)} keys -> tool/i18n/keys.json")
