-- WARN (known source issue): products with no category in the source.

select product_id
from "neondb"."gold"."dim_product"
where category = 'unknown'