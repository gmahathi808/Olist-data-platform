
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- WARN (known source issue): status says 'delivered' but there is no delivery date.

select order_id, order_status, delivered_at
from "neondb"."gold"."fact_orders"
where order_status = 'delivered' and delivered_at is null
  
  
      
    ) dbt_internal_test