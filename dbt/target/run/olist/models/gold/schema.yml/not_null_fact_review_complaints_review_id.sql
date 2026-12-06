
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select review_id
from "neondb"."gold"."fact_review_complaints"
where review_id is null



  
  
      
    ) dbt_internal_test