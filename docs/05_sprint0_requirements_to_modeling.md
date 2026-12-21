# Sprint 0 Reference Sheet — Artifacts 1–4 Lite (thelook_ecommerce)

> Pre-packaged so you can skip Sprint 0 research and start Sprint 1 immediately. Zero SQL or YAML here—treat this as your reference map as sprints expand horizontally.

---

## Artifact 1: Business Requirements & Stakeholder Questions

**Company context:** *TheLook* is a synthetic apparel e-commerce storefront selling branded items online across multiple countries from regional distribution centers.

| Stakeholder Group | Core Business Question | First Sprint Answered |
|---|---|---|
| **Merchandising & Revenue** | What is gross revenue and order count by order status? | Sprint 1 (Walking Skeleton) |
| **Merchandising & Revenue** | Which product categories and brands drive **gross profit** (not just top-line revenue)? | Sprint 2 (Star Schema) |
| **Merchandising & Revenue** | What is our Average Order Value (AOV) by customer country? | Sprint 2 (Star Schema) |
| **Merchandising & Revenue** | How high are return and cancellation rates? | Sprint 2 (Star Schema) |
| **Growth & Operations** | How long does fulfillment take (order creation to delivery) and how far are items shipped across distribution centers? | Sprint 2 (Star Schema) |
| **Growth & Operations** | Which traffic sources convert web visitors into buyers? | Sprint 5 (`events` funnel) |

---

## Artifact 2: Source & EDA Cheat Sheet (`bigquery-public-data.thelook_ecommerce`)

**Region:** `US` multi-region (matches `profiles.yml` and `dev_janesh`). **Total tables:** 7 (read-only; no ingestion scripts needed).

| Raw Table | Business Role / Grain | Key Concepts & Attributes | Introduced |
|---|---|---|---|
| `orders` | Order header (1 row per order) | `order_id`, `user_id`, `status`, item count, creation/shipping/delivery/return timestamps | Sprint 1 |
| `order_items` | Order line items (1 row per unit sold) | `order_id`, `user_id`, `product_id`, `inventory_item_id`, `sale_price`, `status`, lifecycle timestamps | Sprint 1 |
| `users` | Customer accounts (1 row per user) | `id`, `email`, `age`, `gender`, `country`, `latitude`, `longitude`, `traffic_source`, `created_at` | Sprint 2 |
| `products` | Product catalog (1 row per SKU) | `id`, `category`, `brand`, `retail_price`, catalog `cost` | Sprint 2 |
| `inventory_items` | Physical stock units (1 row per unit) | `id`, `product_id`, `product_distribution_center_id`, unit acquisition cost, sold flag | Sprint 2 |
| `distribution_centers` | Fulfillment warehouses | `id`, `name`, `latitude`, `longitude` | Sprint 2 |
| `events` | Web clickstream (1 row per event) | `user_id`, `event_type`, `traffic_source`, `browser`, `uri`, `created_at` | Sprint 5 |

*(Inspect exact raw column names and sample rows in Chrome's BigQuery Console before writing staging views.)*

**Synthetic quirks to flag & test (don't silently drop rows):**
- **0-day deliveries:** `shipped_at` and `delivered_at` sometimes share identical timestamps (or edge-case orderings worth testing).
- **Extreme distances:** Random user coordinates paired with warehouse coordinates can produce unrealistic shipping distances.
- **Cost/price mismatch risk:** `order_items.sale_price` is purchase-time price; `products` carries catalog `retail_price`/`cost`, while `inventory_items` carries unit acquisition cost.
- **No `_loaded_at` metadata column:** Public static-style dataset; source freshness uses event timestamps (`created_at`) or a small sandbox table copy.

---

## Artifact 3: Business-to-Technical Definitions (Plain English)

| Metric / Term | Business Definition & Grain Notes |
|---|---|
| **Gross Revenue (Sprint 1 baseline)** | Sum of line-item `sale_price` across orders (Sprint 1 breaks totals down by status; exclude or split cancelled/returned orders clearly when discussing net revenue later). |
| **Gross Profit & Gross Margin %** | Line-item `sale_price` minus unit acquisition cost (reconcile against `inventory_items` first, referencing `products` carefully to avoid skewing historical margin). Guard margin division against zero `sale_price`. |
| **Average Order Value (AOV)** | Total order value divided by distinct order count at the **order-header grain** (`fct_orders`), never averaged directly across line items (which double-counts multi-item orders). |
| **Return Rate / Cancellation Rate** | Share of orders (or units) with Returned / Cancelled status divided by total orders (or units) in scope—document chosen numerator/denominator in `docs/02_decision_log.md` during Sprint 2. |
| **Fulfillment Duration** | Elapsed time from order creation (or shipment) to delivery, keeping NULL for unshipped/undelivered orders (avoid imputing `0`, which biases averages downward). |
| **Shipping Distance** | Geographic distance between customer coordinates and fulfilling distribution center coordinates (computed in Sprint 2 via a reusable macro). |
| **Traffic Conversion Funnel** | Ratio of distinct sessions/visitors completing purchase events to total visitors by traffic source (Sprint 5). |

---

## Artifact 4: Target Kimball Star Schema & Bus Matrix

*(Built iteratively—Sprint 1 starts with just 1 baseline fact table; Sprint 2 completes the commerce Star Schema; Sprint 5 adds `fct_events` and an SCD2 snapshot on a mutable `products` copy.)*

### Target Entities & Atomic Grain
| Model | Type | Atomic Grain (1 row per...) | Introduced |
|---|---|---|---|
| `fct_order_items` | Fact | Order line item (`order_items` unit sold) | S1 (baseline) → S2 (profit) → S5 (incremental `merge`) |
| `fct_orders` | Fact | Order header (`order_id`) | S2 |
| `fct_orders_daily` | Fact (agg) | Order calendar date | S5 (`insert_overwrite`) |
| `fct_events` | Fact | Web clickstream event | S5 (`microbatch`) |
| `dim_customers` | Dimension | Customer (`user_id`) | S2 |
| `dim_products` | Dimension | Product SKU (`product_id`) | S2 (→ S4 versioned v1/v2; S5 SCD2 snapshot practice on mutable copy) |
| `dim_distribution_centers` | Dimension | Fulfillment warehouse | S2 |
| `dim_date` | Dimension | Calendar day (independent date spine) | S2 |

### Bus Matrix (Fact × Dimension)
| Fact Table | `dim_date` | `dim_customers` | `dim_products` | `dim_distribution_centers` |
|---|:---:|:---:|:---:|:---:|
| `fct_order_items` | X | X | X | X (via inventory unit) |
| `fct_orders` | X | X | — | — |
| `fct_orders_daily` | X | — | — | — |
| `fct_events` | X | X (nullable for anon) | — | — |