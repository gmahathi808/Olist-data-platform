-- WARN (known source issue): orders with no items (mostly canceled/unavailable).

select order_id, order_status
from "neondb"."gold"."fact_orders"
where items_count = 0