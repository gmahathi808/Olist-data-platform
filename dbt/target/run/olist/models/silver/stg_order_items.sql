
  create view "neondb"."silver"."stg_order_items__dbt_tmp"
    
    
  as (
    -- Silver: one row per item in an order.
select
    order_id,
    order_item_id::int                  as order_item_id,
    product_id,
    seller_id,
    shipping_limit_date::timestamp      as shipping_limit_at,
    price::numeric(10, 2)               as price,
    freight_value::numeric(10, 2)       as freight_value
from "neondb"."raw"."order_items"
  );