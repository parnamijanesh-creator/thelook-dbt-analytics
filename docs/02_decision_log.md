# Decision Log (ADRs) — thelook-dbt-analytics

## ADR-001 (2026-12-21): Python 3.12 + dbt Core 1.11 Isolation
- **Decision:** Set `requires-python = ">=3.12,<3.14"` in `pyproject.toml`, pin `.python-version` to `3.12`, and lock `dbt-core==1.11.17` and `dbt-bigquery==1.11.3` via `uv` (`~=1.11.0`). Invoke commands via `uv run dbt ...`.
- **Rationale:** Matches the dbt Analytics Engineering Certification (1.11) and keeps runs isolated from the global `~/.local/bin/dbt` (`2.0.14`) binary even in unactivated shells.

## ADR-002 (2026-12-21): BigQuery in Chrome + Service-Account Key Outside Git
- **Decision:** Use BigQuery Console in Google Chrome for exploration, bytes-scanned checks, and Job History. Authenticate local dbt via `method: service-account` using `/Users/janeshparnami/Work/JaneshDevelopment/DataEngineering/Projects/DBT/ecommerce/Credentials/thelook-sa.json` (`chmod 600`, stored above the Git root; no `gcloud` CLI installed).
- **Rationale:** Replicates the Snowflake Chrome-tab workflow while keeping credential files outside version control.

## ADR-003 (2026-12-21): Target Dataset `dev_janesh` & Trial-Credit Guardrails
- **Decision:** Configure `~/.dbt/profiles.yml` with GCP Project ID `dbt-certification-project` (no suffix), dev dataset `dev_janesh`, `location: US`, `priority: interactive`, `threads: 4`, `job_retries: 1`, `job_execution_timeout_seconds: 300`, and `maximum_bytes_billed: 1000000000` (1 GB). Defer adding the `prod` target (`thelook_prod`) until Sprint 6.
- **Rationale:** `bigquery-public-data.thelook_ecommerce` resides in the `US` multi-region; the 1 GB scan cap protects GCP trial credits against accidental full scans, and deferring `prod` prevents premature writes during Sprints 1–5.

## ADR-004 (2026-12-21): 4-Tool Workspace & Single `DBT` Notebook Hygiene
- **Decision:** Use Antigravity (plain editor + terminal), Git (+ GitHub backup only), the existing Gemini App sidebar notebook `DBT`, and Obsidian (`dbt-cert-notes/` outside Git). Exclude Google Drive from the active loop. Keep Citi Bike and Healthcare/Synthea chats unchecked in `DBT`. Run 1 chat per sprint (`[S1]`–`[S6]`) inside `DBT` and push quick standalone BigQuery/SQL/`uv`/Git checks to disposable regular Gemini chats outside `DBT`.
- **Rationale:** Avoids duplicating books/docs across notebooks, prevents cross-project context bleed from old Snowflake/Synthea threads, and avoids source-list sprawl inside `DBT`.

## ADR-005 (2026-12-21): Hands-On Zero-Code Coaching Mode
- **Decision:** From Milestone 1.1 onward, write all SQL, Jinja, YAML, and tests manually (no AI-generated code/YAML; Antigravity inline AI suggestions off). Skip Python models and GitHub Actions.
- **Rationale:** Builds durable syntax, debugging, and architectural instincts for the certification exam without CI/billing overhead.

## ADR-S1-1 — Folder-Level Schema & Materialization Defaults (2026-12-22)
- **Decision:** Configure `+materialized: view` / `+schema: staging` (`dev_janesh_staging`) and `+materialized: table` / `+schema: marts` (`dev_janesh_marts`) in `dbt_project.yml`, with no in-file `config()` overrides by default.
- **Rationale:** Keeps layer behavior centralized and enforces dbt's default `<target_schema>_<custom_schema>` collision safety.
- **Impact:** All future staging and mart models inherit defaults automatically; custom `generate_schema_name` logic waits until Sprint 6 (`dev` vs `prod`).

## ADR-S1-2 — Staging Naming & 1-to-1 Contract (2026-12-22)
- **Decision:** Name staging models `stg_thelook_ecommerce__<entity>` (double underscore separating source from entity), keep staging strictly 1-to-1 (explicit columns, no joins/filters/aggregations), and alias colliding fields upfront (`id` -> `order_item_id`, `status` -> `order_status` / `order_item_status`).
- **Rationale:** Preserves raw grain for downstream use cases, keeps DAG lineage clean, and prevents multi-word source ambiguity.
- **Impact:** Remaining 4 commerce tables (Sprint 2) and `events` (Sprint 5) follow the same contract. *(Confirm whether `models/staging/thelook/` is aligned to `thelook_ecommerce/`.)*

## ADR-S1-3 — Retain Both `order_status` and `order_item_status` (2026-12-22)
- **Decision:** Keep both status columns in `fct_order_items` despite zero mismatches and zero nulls in the current snapshot.
- **Rationale:** Synthetic dataset parity is not guaranteed in real commerce feeds, where partial shipments and item-level returns cause order and item statuses to diverge.
- **Impact:** Monitor parity and nulls with a data test in Sprint 2/3 rather than dropping a column; pick intentionally in BI views if stakeholders want one field.

## ADR-S1-4 — Defer Monetary Precision Cast to Sprint 2 (2026-12-22)
- **Decision:** Leave `sale_price` as raw `FLOAT` (`FLOAT64`) for the Sprint 1 walking skeleton and audit monetary casting in Sprint 2.
- **Rationale:** Avoid premature rounding choices before inspecting `products` price/cost column types alongside `order_items.sale_price`.
- **Impact:** Sprint 2 evaluates casting financial amounts to fixed-precision decimal in staging.


## ADR-S1-5 — Documentation Home & Flat Directory-Level YAML Convention (2026-12-22)
- **Decision:** Store grain and column docs in properties YAML (not inline SQL comments), standardize on `.yml` with one file per leaf folder and top-level dictionary (`_<folder>__sources.yml`, `_<folder>__models.yml`), and keep `models/marts/` flat with a single `_marts__models.yml` (no `core/` subfolder for now).
- **Rationale:** Inline SQL comments are excluded from dbt Docs/Catalog, source-named mart files stop fitting once dimensions arrive, and splitting a small mart layer into subfolders adds overhead before reaching ~10 marts.
- **Impact:** Sprint 2 `dim_` models and tests append straight into `_marts__models.yml` (and staging additions into the leaf-folder YAML files). Revisit domain subfolders (e.g., `marts/core/`) only once the mart count warrants it.