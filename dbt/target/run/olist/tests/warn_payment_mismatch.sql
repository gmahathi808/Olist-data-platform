
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- WARN (known source issue): amount paid differs from price + freight by more than R$1.

select order_id, payment_total, order_revenue + freight_total as expected_total
from "neondb"."gold"."fact_orders"
where items_count > 0
  and payment_total is not null
  and abs(payment_total - (order_revenue + freight_total)) > 1
  
  
      
    ) dbt_internal_test