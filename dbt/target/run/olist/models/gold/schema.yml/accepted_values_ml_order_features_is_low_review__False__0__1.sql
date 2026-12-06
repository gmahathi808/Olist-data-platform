
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        is_low_review as value_field,
        count(*) as n_records

    from "neondb"."gold"."ml_order_features"
    group by is_low_review

)

select *
from all_values
where value_field not in (
    0,1
)



  
  
      
    ) dbt_internal_test