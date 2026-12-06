
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- WARN (known source issue): products with no category in the source.

select product_id
from "neondb"."gold"."dim_product"
where category = 'unknown'
  
  
      
    ) dbt_internal_test