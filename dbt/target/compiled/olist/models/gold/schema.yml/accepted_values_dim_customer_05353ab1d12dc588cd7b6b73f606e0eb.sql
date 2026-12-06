
    
    

with all_values as (

    select
        customer_segment as value_field,
        count(*) as n_records

    from "neondb"."gold"."dim_customer"
    group by customer_segment

)

select *
from all_values
where value_field not in (
    'One-time buyer','Returning (2 orders)','Loyal (3+ orders)'
)


