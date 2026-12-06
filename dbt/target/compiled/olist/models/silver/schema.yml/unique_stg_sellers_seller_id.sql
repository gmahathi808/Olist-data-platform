
    
    

select
    seller_id as unique_field,
    count(*) as n_records

from "neondb"."silver"."stg_sellers"
where seller_id is not null
group by seller_id
having count(*) > 1


