-- Gold (PII-safe): orders for the analyst role, with the customer ID hashed.
{{ config(materialized='view', grants={'select': ['analyst']}) }}

select
    order_id,
    md5(customer_unique_id) as customer_key,
    customer_state,
    order_date,
    order_status,
    items_count,
    order_revenue,
    freight_total,
    payment_total,
    main_payment_type,
    review_score,
    delivery_days,
    delay_days,
    is_late
from {{ ref('fact_orders') }}
