-- WARN (known source issue): carrier pickup date is later than the delivery date.
{{ config(severity='warn') }}
select order_id, shipped_at, delivered_at
from {{ ref('fact_orders') }}
where shipped_at > delivered_at
