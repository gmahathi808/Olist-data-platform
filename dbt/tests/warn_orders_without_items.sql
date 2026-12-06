-- WARN (known source issue): orders with no items (mostly canceled/unavailable).
{{ config(severity='warn') }}
select order_id, order_status
from {{ ref('fact_orders') }}
where items_count = 0
