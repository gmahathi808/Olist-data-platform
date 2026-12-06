
  
    

  create  table "neondb"."gold"."fact_orders__dbt_tmp"
  
  
    as
  
  (
    -- Gold: ONE ROW PER ORDER, the main table for analysis and ML.
-- Late delivery rule (see docs/glossary): delivered on a later CALENDAR DAY
-- than the estimated delivery date.
with items as (
    select
        order_id,
        count(*)            as items_count,
        sum(price)          as order_revenue,
        sum(freight_value)  as freight_total
    from "neondb"."silver"."stg_order_items"
    group by order_id
),
payments as (
    select
        order_id,
        sum(payment_value)          as payment_total,
        max(payment_installments)   as max_installments,
        -- the payment type that covered the largest share of the order
        (array_agg(payment_type order by payment_value desc))[1] as main_payment_type
    from "neondb"."silver"."stg_payments"
    group by order_id
)
select
    o.order_id,
    c.customer_unique_id,
    c.state                                      as customer_state,   -- state at the time of THIS order
    o.purchased_at::date                         as order_date,       -- joins to dim_date
    o.order_status,
    o.purchased_at,
    o.approved_at,
    o.shipped_at,
    o.delivered_at,
    o.estimated_delivery_at,

    coalesce(i.items_count, 0)                   as items_count,
    coalesce(i.order_revenue, 0)                 as order_revenue,
    coalesce(i.freight_total, 0)                 as freight_total,
    p.payment_total,
    p.main_payment_type,
    p.max_installments,

    r.review_score,
    r.comment_message is not null                as has_review_comment,

    -- delivery metrics (only for delivered orders)
    (o.delivered_at::date - o.purchased_at::date)            as delivery_days,
    (o.estimated_delivery_at::date - o.purchased_at::date)   as estimated_days,
    (o.delivered_at::date - o.estimated_delivery_at::date)   as delay_days,
    case
        when o.delivered_at is null then null
        when o.delivered_at::date > o.estimated_delivery_at::date then true
        else false
    end                                          as is_late
from "neondb"."silver"."stg_orders" o
join "neondb"."silver"."stg_customers" c on c.customer_id = o.customer_id
left join items    i on i.order_id = o.order_id
left join payments p on p.order_id = o.order_id
left join "neondb"."silver"."stg_reviews" r on r.order_id = o.order_id
  );
  