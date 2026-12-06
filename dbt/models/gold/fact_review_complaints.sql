-- Gold: one row per LLM-tagged low review, joined with the order's delivery facts.
-- Lets us ask: what do unhappy customers complain about, and how is it linked to delivery?
select
    t.review_id,
    t.order_id,
    t.review_score,
    t.category                  as complaint_category,
    t.summary_en                as complaint_summary,
    t.model                     as llm_model,
    f.customer_state,
    f.items_count,
    f.is_late,
    f.delay_days,
    f.delivery_days,
    f.order_revenue
from {{ source('llm', 'review_tags') }} t
join {{ ref('fact_orders') }} f on f.order_id = t.order_id
