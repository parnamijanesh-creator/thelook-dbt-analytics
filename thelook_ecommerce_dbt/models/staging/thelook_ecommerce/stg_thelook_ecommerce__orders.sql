select
    order_id,
    user_id,
    status as order_status,
    gender,
    created_at,
    returned_at,
    shipped_at,
    delivered_at,
    num_of_item
from {{ source('thelook_ecommerce', 'orders') }}

-- 9 columns
-- 124,762 rows
-- returned_at, shipped_at, delivered_at are nullable
-- order_status can be Cancelled, Complete, Processing, Returned, Shipped

-- Staging view
-- Returned same number of rows as source