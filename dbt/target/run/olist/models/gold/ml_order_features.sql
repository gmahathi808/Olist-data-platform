
  
    

  create  table "neondb"."gold"."ml_order_features__dbt_tmp"
  
  
    as
  
  (
    -- Gold: one row per DELIVERED order that has a review, with the features
-- used by the low-review prediction model (notebooks/day4_analysis_ml.ipynb).
--
-- Business use: after delivery, flag orders likely to get a 1-2 star review
-- so customer service can contact the customer first.
--
-- Leakage rule: no column that is created WITH or AFTER the review
-- (e.g. the review comment) is used as a feature.
with item_info as (
    select
        i.order_id,
        count(distinct i.seller_id)                              as n_sellers,
        count(distinct p.category)                               as n_categories,
        (array_agg(p.category order by i.price desc))[1]         as main_category,   -- category of the most expensive item
        (array_agg(s.state order by i.price desc))[1]            as seller_state,
        avg(p.weight_g)                                          as avg_weight_g
    from "neondb"."gold"."fact_order_items" i
    join "neondb"."gold"."dim_product" p on p.product_id = i.product_id
    join "neondb"."gold"."dim_seller"  s on s.seller_id  = i.seller_id
    group by i.order_id
)
select
    f.order_id,
    f.order_date,

    -- target
    f.review_score,
    case when f.review_score <= 2 then 1 else 0 end              as is_low_review,

    -- delivery features
    f.delivery_days,
    f.estimated_days,
    f.delay_days,
    case when f.is_late then 1 else 0 end                        as is_late,

    -- order features
    f.items_count,
    f.order_revenue,
    f.freight_total,
    round(f.freight_total / nullif(f.order_revenue, 0), 3)       as freight_ratio,
    f.max_installments,
    f.main_payment_type,
    extract(month from f.order_date)::int                        as purchase_month,

    -- product / seller / location features
    ii.n_sellers,
    ii.n_categories,
    ii.main_category,
    ii.avg_weight_g,
    f.customer_state,
    ii.seller_state,
    case when ii.seller_state = f.customer_state then 1 else 0 end as same_state
from "neondb"."gold"."fact_orders" f
join item_info ii on ii.order_id = f.order_id
where f.order_status = 'delivered'
  and f.delivered_at is not null
  and f.review_score is not null
  );
  