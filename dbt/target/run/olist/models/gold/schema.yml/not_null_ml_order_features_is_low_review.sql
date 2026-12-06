
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select is_low_review
from "neondb"."gold"."ml_order_features"
where is_low_review is null



  
  
      
    ) dbt_internal_test