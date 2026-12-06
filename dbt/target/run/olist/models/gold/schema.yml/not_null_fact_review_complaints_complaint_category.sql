
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select complaint_category
from "neondb"."gold"."fact_review_complaints"
where complaint_category is null



  
  
      
    ) dbt_internal_test