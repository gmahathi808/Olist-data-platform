
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- ERROR test: total revenue in gold must equal total price in the raw source.
-- Returns a row (= failure) if the two totals differ by more than 1 centavo.
with raw_total as (
    select sum(price::numeric) as amount from "neondb"."raw"."order_items"
),
gold_total as (
    select sum(order_revenue) as amount from "neondb"."gold"."fact_orders"
)
select r.amount as raw_revenue, g.amount as gold_revenue
from raw_total r, gold_total g
where abs(r.amount - g.amount) > 0.01
  
  
      
    ) dbt_internal_test