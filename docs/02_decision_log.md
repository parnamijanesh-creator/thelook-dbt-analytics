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