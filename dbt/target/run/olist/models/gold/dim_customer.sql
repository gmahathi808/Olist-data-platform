
  
    

  create  table "neondb"."gold"."dim_customer__dbt_tmp"
  
  
    as
  
  (
    -- Gold: one row per REAL customer (customer_unique_id).
-- Location = where they placed their most recent order.
-- Segment uses the same rules as the original segmentation notebook.
with customer_orders as (
    select
        c.customer_unique_id,
        c.city,
        c.state,
        c.zip_prefix,
        o.order_id,
        o.purchased_at,
        row_number() over (
            partition by c.customer_unique_id order by o.purchased_at desc
        ) as rn
    from "neondb"."silver"."stg_customers" c
    join "neondb"."silver"."stg_orders" o on o.customer_id = c.customer_id
),
summary as (
    select
        customer_unique_id,
        count(order_id)    as total_orders,
        min(purchased_at)  as first_order_at,
        max(purchased_at)  as last_order_at
    from customer_orders
    group by customer_unique_id
)
select
    s.customer_unique_id,
    co.city,
    co.state,
    co.zip_prefix,
    s.total_orders,
    s.first_order_at,
    s.last_order_at,
    case
        when s.total_orders = 1 then 'One-time buyer'
        when s.total_orders = 2 then 'Returning (2 orders)'
        else 'Loyal (3+ orders)'
    end as customer_segment
from summary s
join customer_orders co
    on co.customer_unique_id = s.customer_unique_id and co.rn = 1
  );
  