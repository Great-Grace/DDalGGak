#!/usr/bin/env bash
# Every Localizations/<lang>.lproj/Localizable.strings must have exactly the English keys,
# non-empty values, and the same format placeholders (%@, %lld) as the key.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
EXPECTED_LANGS="en ko ja zh-Hans es de fr hi ar"

python3 - "$ROOT_DIR/Localizations" $EXPECTED_LANGS <<'PY'
import json, re, subprocess, sys
base, langs = sys.argv[1], sys.argv[2:]
def load(lang, table="Localizable"):
    path = f"{base}/{lang}.lproj/{table}.strings"
    out = subprocess.run(["plutil", "-convert", "json", "-o", "-", path], capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"{path}: {out.stderr.strip() or 'missing or invalid'}")
    return json.loads(out.stdout)
placeholders = lambda s: sorted(re.findall(r"%(?:@|lld|d|%)", s))
errors = []
for table_name in ("Localizable", "InfoPlist", "Windows"):
  english = load("en", table_name)
  for lang in langs:
    table = load(lang, table_name)
    for key in english.keys() - table.keys():
        errors.append(f"{lang}/{table_name}: missing {key!r}")
    for key in table.keys() - english.keys():
        errors.append(f"{lang}/{table_name}: unknown key {key!r}")
    for key, value in table.items():
        if not value.strip():
            errors.append(f"{lang}/{table_name}: empty value for {key!r}")
        elif placeholders(value) != placeholders(english.get(key, value)):
            errors.append(f"{lang}/{table_name}: placeholders differ for {key!r}: {value!r}")
if errors:
    sys.exit("check_localizations: failed\n  " + "\n  ".join(errors))
print(f"check_localizations: {len(langs)} languages OK")
PY
