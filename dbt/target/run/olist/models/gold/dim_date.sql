
  
    

  create  table "neondb"."gold"."dim_date__dbt_tmp"
  
  
    as
  
  (
    -- Gold: calendar table, one row per day from the first order to the last estimated delivery.
with bounds as (
    select
        min(purchased_at)::date           as start_date,
        max(estimated_delivery_at)::date  as end_date
    from "neondb"."silver"."stg_orders"
)
select
    d::date                              as date_day,
    extract(year from d)::int            as year,
    extract(quarter from d)::int         as quarter,
    extract(month from d)::int           as month,
    to_char(d, 'Mon')                    as month_name,
    to_char(d, 'YYYY-MM')                as year_month,
    extract(isodow from d)::int          as day_of_week,      -- 1 = Monday
    extract(isodow from d) in (6, 7)     as is_weekend
from bounds,
     generate_series(bounds.start_date, bounds.end_date, interval '1 day') as d
  );
  