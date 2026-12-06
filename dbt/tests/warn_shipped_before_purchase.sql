-- WARN (known source issue): carrier pickup date is earlier than the purchase date.
{{ config(severity='warn') }}
select order_id, purchased_at, shipped_at
from {{ ref('fact_orders') }}
where shipped_at < purchased_at
