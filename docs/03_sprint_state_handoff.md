# Sprint State Handoff — Phase 0 Complete (Pre-Milestone 1.1)

- **Repo path:** `.../DBT/ecommerce/thelook-dbt-analytics/` (dbt project dir: `thelook_ecommerce_dbt/`)
- **Branch / Git status:** Baseline commit & push to GitHub (`main`) — update tag once pushed
- **Versions:** Python `3.12` (`requires-python = ">=3.12,<3.14"`), `dbt-core 1.11.17`, `dbt-bigquery 1.11.3` (run via `uv run dbt ...`)
- **BigQuery target:** Project `dbt-certification-project` · Dataset `dev_janesh` · `location: US` · `priority: interactive` · `threads: 4` · `timeout: 300s` · `max_bytes_billed: 1 GB`
- **Auth:** `service-account` keyfile outside Git (`.../ecommerce/Credentials/thelook-sa.json`, `chmod 600`; no `gcloud`)
- **Verification:** `uv run dbt debug` passed all checks (`Connection test: [OK connection ok]`)
- **Models / sources live:** None yet (`models/example/` deleted; empty `thelook_ecommerce_dbt:` key in `dbt_project.yml` cleaned)
- **Active constraints:** Zero-code / zero-YAML coaching mode; Chrome BigQuery Console for inspection; Obsidian for takeaways only; Drive excluded
- **Next step:** Start Sprint 1 — **Milestone 1.1** in a fresh `DBT` notebook chat titled `[S1] Walking Skeleton (M1.1–M1.3)`: declare `orders` and `order_items` sources, configure folder defaults in `dbt_project.yml`, verify registered nodes via `uv run dbt parse` / `list`.