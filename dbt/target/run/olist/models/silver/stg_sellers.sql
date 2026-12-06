
  create view "neondb"."silver"."stg_sellers__dbt_tmp"
    
    
  as (
    -- Silver: one row per seller.
select
    seller_id,
    seller_zip_code_prefix          as zip_prefix,
    initcap(trim(seller_city))      as city,
    upper(trim(seller_state))       as state
from "neondb"."raw"."sellers"
  );