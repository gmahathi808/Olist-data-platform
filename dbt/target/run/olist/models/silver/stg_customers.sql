
  create view "neondb"."silver"."stg_customers__dbt_tmp"
    
    
  as (
    -- Silver: one row per customer_id. Note: Olist gives a NEW customer_id for every
-- order, so customer_unique_id is the real person.
select
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix          as zip_prefix,    -- kept as text: leading zeros matter
    initcap(trim(customer_city))      as city,
    upper(trim(customer_state))       as state
from "neondb"."raw"."customers"
  );