
  create view "neondb"."gold"."dim_customer_masked__dbt_tmp"
    
    
  as (
    -- Gold (PII-safe): customer table for the analyst role.
--   customer_unique_id -> MD5 hash (still joins to fact_orders_masked, but is not the real ID)
--   city               -> removed
--   zip_prefix         -> only the first 2 digits (region level)


select
    md5(customer_unique_id)            as customer_key,
    state,
    left(zip_prefix, 2) || 'xxx'       as zip_region,
    total_orders,
    first_order_at,
    last_order_at,
    customer_segment
from "neondb"."gold"."dim_customer"
  );