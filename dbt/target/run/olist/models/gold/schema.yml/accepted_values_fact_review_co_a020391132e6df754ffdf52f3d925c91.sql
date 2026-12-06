
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        complaint_category as value_field,
        count(*) as n_records

    from "neondb"."gold"."fact_review_complaints"
    group by complaint_category

)

select *
from all_values
where value_field not in (
    'not_received','late_delivery','missing_items','wrong_product','damaged_or_defective','not_as_described','service_issue','other'
)



  
  
      
    ) dbt_internal_test