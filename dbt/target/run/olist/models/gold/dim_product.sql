
  
    

  create  table "neondb"."gold"."dim_product__dbt_tmp"
  
  
    as
  
  (
    -- Gold: one row per product.
select
    product_id,
    category,
    category_name_pt,
    photos_qty,
    weight_g,
    length_cm,
    height_cm,
    width_cm
from "neondb"."silver"."stg_products"
  );
  