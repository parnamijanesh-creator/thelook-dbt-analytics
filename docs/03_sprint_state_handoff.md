# Sprint State Handoff — Post-Sprint 1

- **Updated:** 2026-12-22 | **Status:** Sprint 1 (M1.1–M1.3) closed & approved
- **Project:** `thelook-dbt-analytics/thelook_ecommerce_dbt/` (Python 3.12, dbt-core 1.11.17, dbt-bigquery 1.11.3 via uv)
- **Target:** BigQuery `dbt-certification-project`, target `dev`, `US` location, 4 threads, 300s timeout, 1 GB `max_bytes_billed`

## Live Warehouse Resources
- **Sources (read-only `bigquery-public-data.thelook_ecommerce`):** `orders` (9 cols, 124,762 rows), `order_items` (11 cols, 180,901 rows)
- **Staging (`dev_janesh_staging`, views, 1:1):** `stg_thelook_ecommerce__orders`, `stg_thelook_ecommerce__order_items`
- **Marts (`dev_janesh_marts`, table):** `fct_order_items` (180,901 rows, 19.52 MB active logical; grain: 1 row per `order_item_id`)
- **Tests / Freshness / Docs Blocks:** None yet (Sprint 2–3); starter grain descriptions exist in YAML

## Verification Snapshot (S1)
- `dbt parse`: 0 errors, 0 warnings | `dbt list -s +fct_order_items`: 5 nodes
- Gross revenue & distinct orders by `order_status`: ~$10.77M across 124,762 orders (`Shipped` 37,400 / ~$3.23M, `Complete` 31,054 / ~$2.68M, `Processing` 24,996 / ~$2.16M, `Cancelled` 18,703 / ~$1.61M, `Returned` 12,609 / ~$1.08M)
- Costs observed: staging view DDL 0 B (console read 974.7 KB processed / 10 MB min billed); `fct_order_items` build 18.43 MB processed

## Discovered Dataset Quirks
- `sale_price` is `FLOAT` (`FLOAT64`), causing trailing decimal noise in sums
- `order_status` and `order_item_status`: 0 mismatches and 0 nulls across all 180,901 rows in this snapshot (keep both; parity not guaranteed in real feeds)
- `returned_at`, `shipped_at`, `delivered_at` are nullable; all 5 statuses exist on both tables
- 0 orphan orders (distinct `order_id` in `fct_order_items` = 124,762 = raw `orders` count)

## Git / Repo & Open Items
- **Git / GitHub:** Sprint 1 pushed to `main`; sprint branch deleted *(add tag/commit SHA if used)*
- **Layout standard:** Flat `models/marts/` (`_marts__models.yml`, no `core/` subfolder); directory-level `.yml` files per leaf folder and dictionary key
- **Open risk:** GCP trial banner showed 14 days left on 2026-12-22 (~Jan 5, 2027)
- **First S2 commit (if not already done in S1):** Rename `.yaml` -> `.yml`, align staging YAML prefix to its leaf folder, rename `_fct_thelook_ecommerce` -> `_marts__models.yml`, and confirm single source YAML copy

## Sprint 2 Entry Point (M2.1–M2.4)
- Register remaining 4 commerce tables (`users`, `products`, `inventory_items`, `distribution_centers`) and build `dim_` models
- Audit/cast monetary columns to fixed-precision decimal and evaluate moving `gender` out of `fct_order_items` into `dim_users`
- Add starter tests (PK uniqueness/not_null, status parity + null checks) and confirm S1 Git tag before branching