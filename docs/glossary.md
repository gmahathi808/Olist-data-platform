# Business Glossary

Agreed definitions used across the pipeline, dashboard and ML model.
If a number in the dashboard depends on one of these terms, it uses exactly this definition.

| Term | Definition | Where it is calculated |
|---|---|---|
| **Order** | One purchase, identified by `order_id`. An order can contain several items. | `gold.fact_orders` |
| **Customer** | A real person, identified by `customer_unique_id`. Olist creates a new `customer_id` for every order, so `customer_id` is **not** a customer. | `gold.dim_customer` |
| **Revenue** | Sum of item prices, **excluding** freight. In Brazilian reais (R$). | `fact_orders.order_revenue` |
| **Delivered order** | An order with a customer delivery date (`delivered_at` is not null). | `fact_orders.delivered_at` |
| **Late delivery** | A delivered order that arrived on a **later calendar day** than the estimated delivery date. Delivery on the estimated day counts as on time. | `fact_orders.is_late` |
| **Delivery time** | Calendar days from purchase to delivery. | `fact_orders.delivery_days` |
| **Delay** | Delivery date minus estimated date, in days. Positive = late, negative = early. | `fact_orders.delay_days` |
| **Review score** | 1 (worst) to 5 (best). If an order has several reviews, the latest one counts. | `fact_orders.review_score` |
| **Low review** | A review score of 1 or 2. | ML target (Day 4) |
| **One-time buyer** | A customer with exactly 1 order. | `dim_customer.customer_segment` |
| **Returning customer** | A customer with exactly 2 orders. | `dim_customer.customer_segment` |
| **Loyal customer** | A customer with 3 or more orders. | `dim_customer.customer_segment` |
| **Repeat purchase rate** | Returning + loyal customers, divided by all customers. | Analysis (Day 4) |
| **Data quality score** | Percentage of dbt tests that passed in a run. Warnings count as not passed. | `governance.dq_score_history` |

## Decision log

| Date | Decision | Reason |
|---|---|---|
| 2026-12-06 | "Late" compares calendar days, not timestamps. | The estimated date has no time (midnight), so a timestamp comparison marked same-day deliveries as late. Late rate changes from about 8% to 6.8%. |
| 2026-12-06 | Keep only the latest review per order. | 547 orders had more than one review; one score per order is needed for analysis. |
| 2026-12-06 | Products with no category are labelled `unknown`, not dropped. | Dropping them would remove their revenue from totals. |
