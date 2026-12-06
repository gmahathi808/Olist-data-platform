
  create view "neondb"."silver"."stg_payments__dbt_tmp"
    
    
  as (
    -- Silver: one row per payment (an order can be paid in several parts).
select
    order_id,
    payment_sequential::int             as payment_sequential,
    payment_type,
    payment_installments::int           as payment_installments,
    payment_value::numeric(10, 2)       as payment_value
from "neondb"."raw"."payments"
  );