with orders as 
(
    select
        *
    from {{ ref('stg_thelook_ecommerce__orders') }}
),
order_items as 
(
    select
        *
    from {{ ref('stg_thelook_ecommerce__order_items') }}
)
select
    oi.order_item_id,
    oi.order_id,
    oi.user_id,
    oi.product_id,
    oi.inventory_item_id,
    oi.order_item_status,
    oi.created_at as order_item_created_at,
    oi.shipped_at as order_item_shipped_at,
    oi.delivered_at as order_item_delivered_at,
    oi.returned_at as order_item_returned_at,
    oi.sale_price as order_item_sale_price,
    ord.order_status,
    ord.gender,
    ord.created_at as order_created_at,
    ord.returned_at as order_returned_at,
    ord.shipped_at as order_shipped_at,
    ord.delivered_at as order_delivered_at,
    ord.num_of_item as order_num_of_item
from order_items as oi
left join orders as ord
    on oi.order_id = ord.order_id