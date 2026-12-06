-- WARN (known source issue): products with no category in the source.
{{ config(severity='warn') }}
select product_id
from {{ ref('dim_product') }}
where category = 'unknown'
