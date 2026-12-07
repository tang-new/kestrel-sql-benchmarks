#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "==> 1. Verifying SHA-256 checksums..."
sha256sum -c CHECKSUMS.sha256

echo "==> 2. Verifying official BIRD Mini-Dev prediction JSON format (500 x 3 = 1,500)..."
python3 - <<'CHECK_PY'
import json
from pathlib import Path

SEP = "\t----- bird -----\t"
files = [
    "predict_mini_dev_sqlite.json",
    "predict_mini_dev_mysql.json",
    "predict_mini_dev_postgresql.json",
]
for fname in files:
    data = json.loads(Path(fname).read_text(encoding="utf-8"))
    assert isinstance(data, dict) and len(data) == 500, f"{fname}: expected 500 entries, got {len(data)}"
    for i in range(500):
        key = str(i)
        assert key in data, f"{fname}: missing key {key}"
        val = data[key]
        assert isinstance(val, str) and SEP in val, f"{fname} qid={key}: missing official bird separator"
        sql, db_id = val.split(SEP, 1)
        assert sql.strip(), f"{fname} qid={key}: empty SQL"
        assert db_id.strip(), f"{fname} qid={key}: empty db_id"
    print(f"  [OK] {fname}: 500/500 valid BIRD-format entries")
CHECK_PY

echo "==> All offline integrity checks passed."
