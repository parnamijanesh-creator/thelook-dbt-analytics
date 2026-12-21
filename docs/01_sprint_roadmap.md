# Sprint Roadmap — thelook-dbt-analytics (6 Sprints, 20 Milestones)

Target pace: ~18 hrs/week (~2.5–3 weeks hands-on + Week 4 mock exams and conceptual gap reading).
- **Week 1:** Phase 0 (done) + Sprint 1 (~3–4 hrs) + Sprint 2 (~8–10 hrs) + Checkpoint Quiz 1
- **Week 2:** Sprint 3 (~6–8 hrs) + Sprint 4 (~6–8 hrs) + Checkpoint Quiz 2
- **Week 3:** Sprint 5 (~8–10 hrs) + Sprint 6 (~6–8 hrs) + Checkpoint Quiz 3

---

## Sprint 1 — The Walking Skeleton (Vertical Slice) [~3–4 hrs]
- **Scope:** `orders`, `order_items` -> `stg_thelook_orders`, `stg_thelook_order_items` (views) -> baseline `fct_order_items` (table).
- **Goal:** Green end-to-end DAG answering *"What is gross revenue and order count by status?"*
- **Exam Domains:** D1, D5.
- **Milestones:**
  - **M1.1 Source Boundary & Project Defaults:** Declare `orders` and `order_items` sources in staging YAML; configure folder-level materializations and default schema expectations in `dbt_project.yml`; verify registered nodes via `uv run dbt parse` / `list`.
  - **M1.2 Staging Boundary (1:1 Views):** Build both staging views via `{{ source() }}` with GoogleSQL safe casting; apply dbt 1.11 YAML hygiene (`data_tests:` with nested `arguments:`) for `unique`, `not_null`, and `accepted_values`; inspect compiled SQL and `uv run dbt show` before running/testing.
  - **M1.3 Baseline Mart, Integrity & Docs:** Build `fct_order_items` via `{{ ref() }}`; add `relationships` test + 1 singular SQL test; run `uv run dbt build` (observe test-before-downstream-skip behavior); add 1 reusable `doc()` block; generate/serve docs; answer the Sprint 1 business question; commit & push.
- **Exit Gate:** Green `uv run dbt build`, clean lineage DAG in docs, Sprint 1 committed & pushed.

---

## Sprint 2 — Horizontal Expansion, Star Schema & DRY [~8–10 hrs]
- **Scope:** Add `users`, `products`, `inventory_items`, and `distribution_centers` (hold `events` for S5). Full commerce Star Schema: `dim_customers`, `dim_products`, `dim_distribution_centers`, `dim_date`, `fct_order_items` (refactored w/ profit), `fct_orders`.
- **Exam Domains:** D1, D5.
- **Milestones:**
  - **M2.1 Remaining Sources, Ephemeral & Precedence:** Stage the 4 new tables; create 1 ephemeral helper model (confirm no BigQuery object created in Chrome Console, inspect inlined SQL); test config precedence (`dbt_project.yml` `+` prefix vs. YAML vs. in-model config).
  - **M2.2 Packages, Seeds & Custom Macros:** Install `dbt-labs/dbt_utils` (`uv run dbt deps`, commit `package-lock.yml`, ignore `dbt_packages/`); load 1 static CSV seed (regions or shipping SLAs); author 1 reusable business macro (margin or geo distance) + simple `generate_schema_name` override.
  - **M2.3 Legacy Refactor, Intermediate Layer & Jinja Loops:** *Mini-drill:* write one flat legacy GoogleSQL query first, then refactor cleanly into layers. Build `int_` models joining `order_items` + `inventory_items` + `products` (preserving historical revenue vs. catalog/unit cost) with anomaly flags (no silent drops). Build order-rollup `int_` model pivoting status counts via a Jinja loop.
  - **M2.4 Kimball Star Schema & Custom Generic Test:** Build 4 conformed dims (including `dim_date` spine via package), refactored `fct_order_items` w/ surrogate keys, and `fct_orders`. Write 1 parameterized custom generic test (`{% test %}`) applied across multiple models. Answer all Merchandising/Operations questions. Commit & push.
- **Exit Gate:** Green commerce Star Schema, no duplicated logic, business questions answered, committed & pushed.
- **Checkpoint Quiz 1 (in `DBT` notebook, ~15 min):** Domain 01 foundations (Caveon mixed formats: MCQ, Fill-in-the-blank, Matching, Build list, DOMC).

---

## Sprint 3 — Advanced Testing, Source Freshness & Exposures [~6–8 hrs]
- **Scope:** Existing 6 commerce sources and Star Schema models.
- **Exam Domains:** D5, D6.
- **Milestones:**
  - **M3.1 Unit Testing Complex Logic:** Write YAML `unit_tests:` (`given:` / `expect:`) on `int_` edge cases (age bands, return flags, zero `sale_price`, identical timestamps). Intentionally break 1 expectation first to inspect the diff, then fix.
  - **M3.2 Test Hardening, Auditing & Indirect Selection:** Configure `store_failures: true` into a dedicated audit dataset (small `limit`), `where:` filter, `severity`, `warn_if`/`error_if`, and `fail_calc`. Compare all 4 `--indirect-selection` modes (`eager`, `cautious`, `buildable`, `empty`).
  - **M3.3 Source Freshness, Exposures & Selectors:** Configure freshness (`loaded_at_field`, `loaded_at_query`, `filter`, `warn_after`, `error_after`); interpret `uv run dbt source freshness` output (noting static public data behavior). Declare 2 exposures (Revenue Dashboard, Fulfillment Ops Report). Practice `+model`, `model+`, `1+model`, `model+1`, `@model`, `--exclude`, `exposure:`, and `source_status:`. Commit & push.
- **Exit Gate:** Unit tests green, persisted failure table verified in BigQuery Console, freshness interpretable, source-to-exposure lineage visible, committed & pushed.

---

## Sprint 4 — Governance, Contracts, Versioning & Debugging [~6–8 hrs]
- **Scope:** Existing Star Schema marts and intermediate models.
- **Exam Domains:** D1 (`grants`), D2, D3.
- **Milestones:**
  - **M4.1 Contracts & BigQuery Constraints:** Enforce `contract: {enforced: true}` with explicit BigQuery column types on `fct_order_items` and `dim_products`. Add supported constraints (`not_null` enforced; `primary_key`/`foreign_key` metadata-only; `unique`/`check` unsupported on BigQuery). Inspect DDL in `target/run/`. Break a column/type intentionally, read the failure, restore.
  - **M4.2 Model Versioning & Deprecation:** Create v1 and v2 of `dim_products` (or `dim_customers`) with a breaking change, `latest_version`, and `deprecation_date`. Test pinned v1 ref vs. unpinned ref and inspect deprecation warnings.
  - **M4.3 Groups, Access & Grants:** Create 2 groups (e.g., `commerce`, `growth`); test `private`, `protected`, and `public` boundaries (trigger and fix a cross-group violation). Configure `grants:` (study BigQuery `grant_access_to` authorized views conceptually if using a single IAM account).
  - **M4.4 Artifacts & Debugging Lab:** Deliberately introduce and fix solely from `target/compiled/`, `target/run/`, and `logs/dbt.log`: (1) YAML schema/indentation error, (2) Jinja scoping/type error, (3) GoogleSQL runtime error. Write a 3-row postmortem. Commit & push.
- **Exit Gate:** Contracts enforced, versioning active, group boundaries verified, debugging drill complete, committed & pushed.
- **Checkpoint Quiz 2 (in `DBT` notebook, ~15 min):** Domains 02 & 03 (Caveon mixed formats).

---

## Sprint 5 — Scale, Incremental Strategies, Microbatch & Snapshots [~8–10 hrs]
- **Scope:** Add 7th table (`events`) + small mutable copied subset of `products` (20–50 rows) in `dev_janesh` for snapshots.
- **Exam Domains:** D1 (advanced), D5 (incremental test callback).
- **Milestones:**
  - **M5.1 Incremental `merge` & Schema Evolution:** Simulate Day 1 vs. Day 2 arrivals via a staging date cutoff; convert `fct_order_items` to `incremental` (`merge`, `unique_key`, `cluster_by`). Compare bytes processed in BigQuery Console Job History. Test all 4 `on_schema_change` modes (`ignore`, `append_new_columns`, `sync_all_columns`, `fail`). *Callback:* apply a `where:`-scoped `not_null` test directly on incremental `fct_order_items`.
  - **M5.2 Partitioned `insert_overwrite` & `microbatch`:** Build `fct_orders_daily` (`insert_overwrite` + `partition_by`). Stage `events` with `event_time` on upstream parent; build `fct_events` (`microbatch`, `event_time`, `begin`, `batch_size`, `lookback`, required `partition_by`). Run multi-batch + targeted `--event-time-start`/`--event-time-end` backfill; verify partition pruning in BigQuery Job History.
  - **M5.3 YAML SCD Type 2 Snapshots:** Configure a YAML snapshot on the mutable `products` subset (`timestamp` vs. `check`, `invalidate_hard_deletes: true`). Modify price, insert SKU, delete row, re-run `uv run dbt snapshot`, verify `dbt_valid_from`/`dbt_valid_to`.
  - **M5.4 Dry-Runs & Sampling:** Compare terminal results and BigQuery bytes billed across `--empty`, `--sample`, normal incremental, and `--full-refresh`. Commit & push.
- **Exit Gate:** `events` live, all 3 BigQuery incremental strategies + SCD2 verified in Job History, dry-run/sample flags benchmarked, committed & pushed.

---

## Sprint 6 — Local Production Ops, State, Slim CI & Auditing [~6–8 hrs]
- **Scope:** Full 7-table project + `prod` target in `~/.dbt/profiles.yml` (`thelook_prod`, `maximum_bytes_billed: 5000000000`) + untracked `prod_state/`.
- **Exam Domains:** D1 (packages), D3 (flags), D4, D7.
- **Milestones:**
  - **M6.1 Dev/Prod Isolation & Baseline Manifest:** Add `prod` target (`thelook_prod`) in `~/.dbt/profiles.yml`; update `generate_schema_name` keyed on `target.name`; run a clean build on `main` targeting `prod`; copy `manifest.json` (and `run_results.json`) into gitignored `prod_state/`; confirm untracked via `git status`.
  - **M6.2 Local Slim CI, State Selectors & `--defer` vs. `clone`:** On a feature branch, make 4 distinct edits (SQL body, config, contract, new model). Test `state:modified+`, `.body`, `.configs`, `.contract`, `.relation`, and `state:new` against `prod_state/`. Compare `--defer` (and `--favor-state`) vs. `uv run dbt clone --state`, explicitly checking how `clone` handles incremental models. Clean up scratch edits.
  - **M6.3 Failure Injection, Circuit Breaking & Recovery:** Break 1 mid-DAG model; run `--fail-fast` (`-x`), fix SQL, recover via `uv run dbt retry` (confirm passed upstream nodes skip). Benchmark `threads: 1` vs. `4`.
  - **M6.4 Hooks, Vars, Analyses, Flags & Evaluator:** Add a lightweight `pre-hook`/`post-hook` (compare with `on-run-end`); parameterize 1 cutoff via `--vars`; move 1–2 stakeholder queries to `analyses/` (verify no warehouse objects built); configure `flags:` in `dbt_project.yml` (including `warn_error_options` and dbt 1.11 behavior-change flags); run `dbt-labs/dbt_project_evaluator` and fix at least 1 real finding. Tag `v1.0.0` & push.
- **Exit Gate:** Local Slim CI + `clone` + `retry` verified, evaluator clean, `v1.0.0` tagged on GitHub.
- **Checkpoint Quiz 3 (in `DBT` notebook, ~15 min):** Domains 04, 05, 06, 07 + S5 incremental (Caveon mixed formats).

---

## Post-Sprint 6 Certification Wrap-Up
- Read conceptual-only exam topics (Python models API, multi-repo dbt Mesh, dbt Platform UI & Semantic Layer/MetricFlow, Snowflake `delete+insert`/cloning & Databricks Liquid Clustering/`replace_where`).
- Complete 2–3 full-length 65-question mock exams inside the `DBT` notebook; review weak domains via Obsidian recall notes.
- Drop idle BigQuery datasets (`dev_janesh`, `thelook_prod`, audit, clones) in Chrome Console to preserve trial credits.