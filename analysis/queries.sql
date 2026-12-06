-- ============================================================
-- Olist business analysis on the GOLD layer (PostgreSQL)
-- Originally written for SQLite on the raw CSV tables; now uses the
-- cleaned star schema, so no manual joins to translation tables.
-- Definitions (revenue, late delivery, ...) follow docs/glossary.md.
-- ============================================================


-- ------------------------------------------------------------
-- Q1a: Top 10 product categories by revenue
-- ------------------------------------------------------------
SELECT
    p.category,
    ROUND(SUM(i.price), 2)        AS total_revenue,
    COUNT(DISTINCT i.order_id)    AS num_orders
FROM gold.fact_order_items i
JOIN gold.dim_product p ON p.product_id = i.product_id
GROUP BY p.category
ORDER BY total_revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- Q1b: Top 10 states by revenue
-- ------------------------------------------------------------
SELECT
    customer_state                AS state,
    ROUND(SUM(order_revenue), 2)  AS total_revenue,
    COUNT(*)                      AS num_orders
FROM gold.fact_orders
WHERE items_count > 0
GROUP BY customer_state
ORDER BY total_revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- Q2: Monthly revenue and order trend
-- ------------------------------------------------------------
SELECT
    d.year_month                    AS month,
    ROUND(SUM(f.order_revenue), 2)  AS total_revenue,
    COUNT(*)                        AS num_orders
FROM gold.fact_orders f
JOIN gold.dim_date d ON d.date_day = f.order_date
WHERE f.items_count > 0
GROUP BY d.year_month
ORDER BY d.year_month;


-- ------------------------------------------------------------
-- Q3: Customer segments and the revenue they bring
--     (moved from the Python notebook into SQL)
-- ------------------------------------------------------------
SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_unique_id)                  AS customers,
    ROUND(SUM(f.order_revenue), 2)                        AS total_revenue,
    ROUND(100.0 * SUM(f.order_revenue)
          / SUM(SUM(f.order_revenue)) OVER (), 1)         AS pct_of_revenue
FROM gold.dim_customer c
JOIN gold.fact_orders f ON f.customer_unique_id = c.customer_unique_id
GROUP BY c.customer_segment
ORDER BY customers DESC;


-- ------------------------------------------------------------
-- Q4: Late delivery % by state (states with > 100 delivered orders)
--     "Late" = delivered on a later calendar day than estimated.
-- ------------------------------------------------------------
SELECT
    customer_state                              AS state,
    COUNT(*)                                    AS delivered_orders,
    SUM(CASE WHEN is_late THEN 1 ELSE 0 END)    AS late_orders,
    ROUND(100.0 * AVG(CASE WHEN is_late THEN 1 ELSE 0 END), 1) AS pct_late
FROM gold.fact_orders
WHERE is_late IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) > 100
ORDER BY pct_late DESC
LIMIT 10;


-- ------------------------------------------------------------
-- Q5 (new): Does late delivery hurt reviews?
-- ------------------------------------------------------------
SELECT
    CASE WHEN is_late THEN 'Late' ELSE 'On time' END    AS delivery,
    COUNT(*)                                            AS orders,
    ROUND(AVG(review_score), 2)                         AS avg_review,
    ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END), 1) AS pct_low_reviews
FROM gold.fact_orders
WHERE is_late IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;
