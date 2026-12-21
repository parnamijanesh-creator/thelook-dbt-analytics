# Project Charter — thelook-dbt-analytics

## Objective
Build a hands-on, end-to-end dbt Core 1.11 analytics engineering project on BigQuery to prepare for the **dbt Analytics Engineering Certification Exam** (dbt Core 1.11 edition: 2 hours, 65 questions including unmarked unscored items, 65% passing score, 2-year validity, $200 fee listed in the study guide—confirm current fee before booking) while locking in hands-on muscle memory with zero AI-written pipeline code.

## Dataset & Business Questions
- **Source:** `bigquery-public-data.thelook_ecommerce` (7 read-only public tables in the `US` multi-region; no ingestion script required).
- **Merchandising & Revenue:** Gross revenue and order count by status; gross profit (not just revenue) by category and brand; AOV by country; return and cancellation rates.
- **Growth & Operations:** Fulfillment duration and shipping distance across distribution centers; traffic source conversion funnel.
- **Known Dataset Quirks:**
  - `location: US` is required on the BigQuery profile and datasets (cross-region queries fail).
  - Synthetic timestamps can produce 0-day deliveries or extreme geo distances (flag and test rather than silently dropping rows).
  - Historical `order_items.sale_price` differs from catalog `products.retail_price`/`cost` and unit-level `inventory_items.cost`.
  - No ingestion audit column (`_loaded_at`); source freshness uses event timestamps (`created_at`) or a small sandbox table copy.

## Tech Stack & Finalized Environment
- **Warehouse UI:** BigQuery in Google Chrome (`console.cloud.google.com/bigquery`) for schema browsing, ad-hoc exploration, bytes-scanned checks, partition pruning, and Job History.
- **Local Editor & Terminal:** Antigravity IDE (plain editor + terminal; inline AI suggestions off).
- **Python & dbt:** `uv` + Python `3.12` (`requires-python = ">=3.12,<3.14"`), `dbt-core==1.11.17`, `dbt-bigquery==1.11.3` (pinned via `~=1.11.0`). Always run commands with `uv run dbt ...` to avoid accidentally calling the global `~/.local/bin/dbt` (`2.0.14`) binary.
- **GCP Connection & Guardrails:**
  - Project ID: `dbt-certification-project`
  - Auth: `method: service-account` using keyfile at `/Users/janeshparnami/Work/JaneshDevelopment/DataEngineering/Projects/DBT/ecommerce/Credentials/thelook-sa.json` (`chmod 600`, stored outside Git; no `gcloud` CLI required).
  - Dev target (`profiles.yml` at `~/.dbt/profiles.yml`): dataset `dev_janesh`, `location: US`, `priority: interactive`, `threads: 4`, `job_retries: 1`, `job_execution_timeout_seconds: 300`, `maximum_bytes_billed: 1000000000` (1 GB).
  - Future datasets: `thelook_prod` (added in Sprint 6) and a dedicated test-failure audit dataset (added in Sprint 3).
  - Post-project cleanup: drop `dev_janesh`, `thelook_prod`, audit, and clone datasets after finishing to protect GCP trial credits.
- **Version Control:** Local Git + GitHub (`thelook-dbt-analytics`) strictly for version control and backup.

## 4-Tool Workflow Contract
- **Antigravity IDE (Editor + Terminal):** Manual SQL/YAML/Jinja coding, `uv run dbt ...` execution, and Git commands.
- **Git (`thelook-dbt-analytics`):** Single source of truth for code, `docs/00–05`, `docs/sprints/`, and `docs/reviews/`.
- **Gemini App Sidebar Notebook (`DBT`):** Grounded in books, dbt docs, the 1.11 study guide, and uploaded living docs (`00_`, `01_`, `02_`, `03_`, `05_`). Holds 1 active chat per sprint (`[S1]`–`[S6]`), Checkpoint Quizzes 1–3, and dbt 1.11 concept deep-dives. Non-project chats (Citi Bike, Healthcare/Synthea) remain unchecked. Quick standalone BigQuery/SQL/`uv`/Git questions go to disposable regular Gemini chats outside the notebook.
- **Obsidian (`dbt-cert-notes/`):** Personal distilled learning outside the Git repo (`01-Concepts/`, `02-Sprint-Retros/`, `03-Recall-Cards/`). Do not duplicate SQL models or sprint specs in Obsidian.
- **Excluded Tools:** Google Drive is excluded from the active working loop.

## Coaching & Execution Rules
- **Phase 0 Setup:** Complete commands and config review allowed (one-time exception; completed).
- **Sprints 1–6:** Strictly **zero code, zero SQL, zero YAML** from the AI. Coaching provides problem briefs, file/node boundaries, milestone reviews, and reinforcement questions only.
- **Review Evidence Pack:** After each milestone, share the SQL/YAML you wrote, the `uv run dbt` terminal summary (pass/warn/error, timing, rows/bytes if shown), and any blocker or compiled-SQL mismatch.

## Explicitly Out of Scope (Conceptual Exam Reading Only)
- **Python models** (`def model(dbt, session):`, BigQuery `bigframes` + Colab Enterprise + GCS vs. Snowflake Snowpark) — skipped to avoid notebook/billing overhead.
- **CI/CD servers & GitHub Actions** — Slim CI runs completely locally via untracked `prod_state/manifest.json`.
- **Multi-repo dbt Mesh**, **dbt Platform/Cloud UI** (scheduler, Studio IDE, webhooks, Catalog/Explorer), and **Semantic Layer / MetricFlow**.
- **Other warehouse incremental dialects** — Snowflake `delete+insert` / zero-copy cloning and Databricks Liquid Clustering / `replace_where`.