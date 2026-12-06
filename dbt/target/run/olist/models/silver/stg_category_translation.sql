
  create view "neondb"."silver"."stg_category_translation__dbt_tmp"
    
    
  as (
    -- Silver: Portuguese -> English category names.
-- Two categories are missing from Olist's translation file, so we add them here.
select
    product_category_name,
    product_category_name_english
from "neondb"."raw"."category_translation"

union all

select * from (values
    ('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_and_food_preparers'),
    ('pc_gamer', 'pc_gamer')
) as missing(product_category_name, product_category_name_english)
  );