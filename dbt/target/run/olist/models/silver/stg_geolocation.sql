
  create view "neondb"."silver"."stg_geolocation__dbt_tmp"
    
    
  as (
    -- Silver: ONE location per zip prefix.
-- The raw table has ~1 million rows with many points per zip prefix;
-- we average them so it can be joined to customers and sellers.
select
    geolocation_zip_code_prefix                 as zip_prefix,
    avg(geolocation_lat::numeric)::numeric(9, 6) as latitude,
    avg(geolocation_lng::numeric)::numeric(9, 6) as longitude,
    min(upper(geolocation_state))               as state
from "neondb"."raw"."geolocation"
group by geolocation_zip_code_prefix
  );