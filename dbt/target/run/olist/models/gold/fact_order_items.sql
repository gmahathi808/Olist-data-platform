
  
    

  create  table "neondb"."gold"."fact_order_items__dbt_tmp"
  
  
    as
  
  (
    -- Gold: ONE ROW PER ITEM in an order. Used for revenue by category and by seller.
select
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    o.purchased_at::date   as order_date,
    i.price,
    i.freight_value
from "neondb"."silver"."stg_order_items" i
join "neondb"."silver"."stg_orders" o on o.order_id = i.order_id
  );
  