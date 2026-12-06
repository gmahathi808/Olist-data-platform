-- WARN (known source issue): carrier pickup date is later than the delivery date.

select order_id, shipped_at, delivered_at
from "neondb"."gold"."fact_orders"
where shipped_at > delivered_at