
  create view "neondb"."silver"."stg_products__dbt_tmp"
    
    
  as (
    -- Silver: one row per product, with the English category name.
-- Source columns are misspelled ("lenght"); we fix the names here.
-- 610 products have no category in the source: labelled 'unknown'.
select
    p.product_id,
    p.product_category_name                                   as category_name_pt,
    coalesce(t.product_category_name_english, 'unknown')      as category,
    p.product_name_lenght::int                                as name_length,
    p.product_description_lenght::int                         as description_length,
    p.product_photos_qty::int                                 as photos_qty,
    p.product_weight_g::int                                   as weight_g,
    p.product_length_cm::int                                  as length_cm,
    p.product_height_cm::int                                  as height_cm,
    p.product_width_cm::int                                   as width_cm
from "neondb"."raw"."products" p
left join "neondb"."silver"."stg_category_translation" t
    on p.product_category_name = t.product_category_name
  );