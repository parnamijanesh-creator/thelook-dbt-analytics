select
    id as order_item_id,
    order_id,
    user_id,
    product_id,
    inventory_item_id,
    status as order_item_status,
    created_at,
    shipped_at,
    delivered_at,
    returned_at,
    sale_price
from {{ source('thelook_ecommerce', 'order_items') }}

-- 11 columns
-- 180,901 rows
-- returned_at, shipped_at, delivered_at are nullable
-- order_status can be Cancelled, Complete, Processing, Returned, Shipped

-- Staging view
-- Returned same number of rows as source