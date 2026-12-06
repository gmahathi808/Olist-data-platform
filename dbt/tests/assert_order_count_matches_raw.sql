-- ERROR test: no order may be lost or duplicated between raw and gold.
select
    (select count(*) from {{ source('raw', 'orders') }}) as raw_orders,
    (select count(*) from {{ ref('fact_orders') }})       as gold_orders
where (select count(*) from {{ source('raw', 'orders') }})
   <> (select count(*) from {{ ref('fact_orders') }})
