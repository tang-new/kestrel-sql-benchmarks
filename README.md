# Kestrel-SQL Benchmarks

Public evaluation reports, verifiable SQL predictions, and SHA-256 integrity manifests for **Kestrel-SQL**.

---

## Published Benchmark Results

| Benchmark | Split & Protocol | Backbone Model | SQLite | MySQL | PostgreSQL | **Overall EX** | Report & Predictions |
| :--- | :--- | :--- | ---: | ---: | ---: | ---: | :--- |
| **BIRD Mini-Dev 2026** (`birdsql/bird_mini_dev`) | `2026-10-28` release · 500 × 3 dialects (1,500 queries, strict 30s EX) | `DeepSeek-V4.1-Flash` | **88.20%** | **81.20%** | **83.40%** | **84.27%** (`1,264/1,500`) | [Report & Predictions](benchmarks/bird-mini-dev-2026/README.md) |

---

## Verification Policy

- All reported numbers use strict official execution accuracy (`EX`, exact row-set equality, `30.0s` timeout).
- Full prediction files in official benchmark submission format (`predict_mini_dev_*.json`) and `CHECKSUMS.sha256` manifests are provided for independent re-scoring.
- No gold SQL or test answers are accessed during inference or offline database profiling.
