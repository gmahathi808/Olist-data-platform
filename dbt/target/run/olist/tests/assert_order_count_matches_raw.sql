
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- ERROR test: no order may be lost or duplicated between raw and gold.
select
    (select count(*) from "neondb"."raw"."orders") as raw_orders,
    (select count(*) from "neondb"."gold"."fact_orders")       as gold_orders
where (select count(*) from "neondb"."raw"."orders")
   <> (select count(*) from "neondb"."gold"."fact_orders")
  
  
      
    ) dbt_internal_test