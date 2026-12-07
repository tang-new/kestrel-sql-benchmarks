# BIRD Mini-Dev 2026 — Kestrel-SQL + DeepSeek-V4.1-Flash

Public evaluation report and verifiable predictions for **Kestrel-SQL + DeepSeek-V4.1-Flash** across all three dialects of the updated **BIRD Mini-Dev (`2026-10-28`)** benchmark (**500 questions × 3 dialects = 1,500 queries**).

---

## Official Execution Accuracy (EX) Summary

Evaluated with strict set equality (`set(predicted_rows) == set(gold_rows)`) and the official **30.0-second** per-query timeout across all 500 aligned questions (`0`–`499`) per dialect from [`birdsql/bird_mini_dev`](https://huggingface.co/datasets/birdsql/bird_mini_dev) (`2026-10-28` release), using official BIRD Docker database images (`bird-mini-dev-sqlite`, `bird-mini-dev-mysql`, `bird-mini-dev-postgresql`).

| Model / System | SQLite (500) | MySQL (500) | PostgreSQL (500) | **Overall (1,500)** |
| :--- | ---: | ---: | ---: | ---: |
| **Kestrel-SQL + DeepSeek-V4.1-Flash** | **88.20%** (`441/500`) | **81.20%** (`406/500`) | **83.40%** (`417/500`) | **84.27%** (`1,264/1,500`) |
| *Reference: Claude Sonnet 5.5 (Baseline)* | 86.60% | 80.40% | 85.60% | 84.20% |
| *Reference: DeepSeek-V4.1-Flash (Baseline)* | 61.00% | 55.80% | 62.20% | 59.67% |
| **Gain over DeepSeek-V4.1-Flash Baseline** | **+27.20 pp** | **+25.40 pp** | **+21.20 pp** | **+24.60 pp** |

- **Executable Rate**: **`1,500 / 1,500` (`100.00%`)** — zero SQL syntax errors, runtime errors, or prediction timeouts across all three dialects.
- **Note on MySQL 30s Reference-Query Timeouts**: On the stock `bird-mini-dev-mysql` Docker image (MySQL 8.4, default `128 MB` InnoDB buffer pool), 6 official MySQL gold queries (`question_id`: `174`, `483`, `486`, `487`, `490`, `494`) exceeded the 30-second execution limit while all 500 of our predicted queries succeeded without error. Strictly following official `evaluation_ex.py` rules, **all 6 are scored as incorrect (`0`) in the headline `81.20%` MySQL / `84.27%` Overall score above**. (When those slow reference queries are given extended execution time for diagnostic inspection, 5 of the 6 predicted queries match the exact gold result set, corresponding to `411/500 = 82.20%` on MySQL and `1,269/1,500 = 84.60%` overall.)

---

## Breakdown by Difficulty

Each dialect split in BIRD Mini-Dev `2026-10-28` contains **8 Simple**, **32 Moderate**, and **460 Challenging** questions.

| Dialect | Simple (8) | Moderate (32) | Challenging (460) | **Total (500)** | Executable |
| :--- | ---: | ---: | ---: | ---: | ---: |
| **SQLite** | 75.00% (`6/8`) | 87.50% (`28/32`) | 88.48% (`407/460`) | **88.20%** (`441/500`) | 500/500 (100%) |
| **MySQL** | 87.50% (`7/8`) | 84.38% (`27/32`) | 80.87% (`372/460`) | **81.20%** (`406/500`) | 500/500 (100%) |
| **PostgreSQL** | 87.50% (`7/8`) | 84.38% (`27/32`) | 83.26% (`383/460`) | **83.40%** (`417/500`) | 500/500 (100%) |

---

## Per-Database Execution Accuracy (Strict 30s EX)

| Database | Queries | SQLite | MySQL | PostgreSQL |
| :--- | ---: | ---: | ---: | ---: |
| `california_schools` | 49 | 42/49 (85.71%) | 40/49 (81.63%) | 42/49 (85.71%) |
| `card_games` | 69 | 55/69 (79.71%) | 54/69 (78.26%) | 54/69 (78.26%) |
| `codebase_community` | 31 | 27/31 (87.10%) | 24/31 (77.42%) | 24/31 (77.42%) |
| `debit_card_specializing` | 14 | 13/14 (92.86%) | 12/14 (85.71%) | 11/14 (78.57%) |
| `european_football_2` | 31 | 29/31 (93.55%) | 27/31 (87.10%) | 28/31 (90.32%) |
| `financial` | 46 | 42/46 (91.30%) | 37/46 (80.43%) | 36/46 (78.26%) |
| `formula_1` | 55 | 52/55 (94.55%) | 50/55 (90.91%) | 50/55 (90.91%) |
| `student_club` | 37 | 33/37 (89.19%) | 30/37 (81.08%) | 32/37 (86.49%) |
| `superhero` | 50 | 46/50 (92.00%) | 41/50 (82.00%) | 42/50 (84.00%) |
| `thrombosis_prediction` | 86 | 72/86 (83.72%) | 67/86 (77.91%) | 68/86 (79.07%) |
| `toxicology` | 32 | 30/32 (93.75%) | 24/32 (75.00%) | 30/32 (93.75%) |
| **Total** | **500** | **441/500 (88.20%)** | **406/500 (81.20%)** | **417/500 (83.40%)** |

---

## Method & Integrity Disclosure

- **Backbone Model**: `DeepSeek-V4.1-Flash` (`deepseek-flash`) used consistently across all runs (no frontier-model routing or multi-family ensembling).
- **High-Level Approach**: **Kestrel-SQL** is organized into three high-level capabilities:
  1. **Offline Database Profiling**: Builds cached column-level statistical profiles per database and SQL dialect strictly from database contents (row counts, nullability, empty strings, uniqueness, value ranges, and frequent/tail values), without accessing any benchmark questions, evidence, or gold SQL.
  2. **Dialect-Aware Candidate Synthesis**: Uses `DeepSeek-V4.1-Flash` to generate and verify executable candidate SQL queries adapted to SQLite, MySQL, and PostgreSQL.
  3. **Profile-Guided Execution Verification**: Groups executed candidates by exact result-set equivalence and resolves disagreements using a denoised schema view, cached column profiles, and lightweight read-only SQL probes.
- **Oracle Knowledge (`evidence`)**: Official BIRD `evidence` field is enabled, matching standard BIRD Mini-Dev evaluation settings.
- **Evaluation Strictness & Integrity**: All reported scores use strict exact row-set equality (`set(predicted_rows) == set(gold_rows)`) with zero floating-point/rounding tolerance and the official `30.0s` timeout. Gold SQL is never exposed to any component; zero question-specific hardcoding or post-hoc manual editing.
- **Implementation**: System internals remain closed-source; all 1,500 predicted queries in official BIRD format are published here for independent re-scoring.
---

## Artifacts & Independent Verification

| File | Description | SHA-256 |
| :--- | :--- | :--- |
| [`predict_mini_dev_sqlite.json`](benchmarks/bird-mini-dev-2026/predict_mini_dev_sqlite.json) | 500 SQLite predictions (`<SQL>\t----- bird -----\t<db_id>`) | `d7dca6755cade7fc4f7a128148660912a9b092510741be8138692e117ad20db4` |
| [`predict_mini_dev_mysql.json`](benchmarks/bird-mini-dev-2026/predict_mini_dev_mysql.json) | 500 MySQL predictions (`<SQL>\t----- bird -----\t<db_id>`) | `8d2aa00e8141c09eb273de96b86d29067d2e579a13e93eee86e8d2b3ffc4989d` |
| [`predict_mini_dev_postgresql.json`](benchmarks/bird-mini-dev-2026/predict_mini_dev_postgresql.json) | 500 PostgreSQL predictions (`<SQL>\t----- bird -----\t<db_id>`) | `7d05bdbeb970c1081f4936e51c169f743bd4bd425d3851641df5598fbd34fa28` |
| [`eval_summary.json`](benchmarks/bird-mini-dev-2026/eval_summary.json) | Structured per-dialect, per-difficulty, and per-database EX summary | `90eed11a372733ed237257fdbad36e5c2fca63d78fac1d76505006c054afd06f` |
| [`metadata.json`](benchmarks/bird-mini-dev-2026/metadata.json) | Machine-readable scorecard and artifact hashes | `1c787a557cc713711c26ba304112dea768908aa971f197aa5c88490cd7a9132f` |
| [`CHECKSUMS.sha256`](benchmarks/bird-mini-dev-2026/CHECKSUMS.sha256) | SHA-256 verification manifest | — |
| [`verify.sh`](benchmarks/bird-mini-dev-2026/verify.sh) | Offline checksum and official BIRD format verification script | — |

### Run Offline Integrity Verification

```bash
cd benchmarks/bird-mini-dev-2026
./verify.sh
```

### Independent Re-Scoring with Official `bird-bench/mini_dev`

The three `predict_mini_dev_<dialect>.json` files follow the exact official BIRD format expected by [`bird-bench/mini_dev`](https://github.com/bird-bench/mini_dev) `evaluation/evaluation_ex.py` (`--meta_time_out 30.0`) and can be re-evaluated directly against the official `2026-10-28` BIRD Mini-Dev splits and database images.
