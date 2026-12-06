-- ERROR test: every item must have a price above zero.
select order_id, order_item_id, price
from "neondb"."gold"."fact_order_items"
where price <= 0