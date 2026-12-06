
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- ERROR test: every item must have a price above zero.
select order_id, order_item_id, price
from "neondb"."gold"."fact_order_items"
where price <= 0
  
  
      
    ) dbt_internal_test