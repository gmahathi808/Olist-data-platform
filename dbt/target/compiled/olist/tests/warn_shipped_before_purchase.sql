-- WARN (known source issue): carrier pickup date is earlier than the purchase date.

select order_id, purchased_at, shipped_at
from "neondb"."gold"."fact_orders"
where shipped_at < purchased_at