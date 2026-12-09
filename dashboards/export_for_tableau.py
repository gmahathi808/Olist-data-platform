"""
export_for_tableau.py - Day 6: export dashboard data from the gold layer to CSV.

Tableau Public cannot connect to PostgreSQL, and anything published there is
PUBLIC (anyone can download the data). So this script exports ONLY:
  - the masked gold views (customer ID hashed, no city), and
  - tables with no personal data.

Run from the project folder:
    python dashboards/export_for_tableau.py
Output: dashboards/data/tableau_*.csv  (one file per dashboard data source)
"""

import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")

QUERIES = {
    # One row per order (masked): KPIs, trend, late delivery by state, delay buckets
    "orders": """
        SELECT
            order_id,
            customer_key,
            customer_state,
            order_date,
            order_status,
            items_count,
            order_revenue,
            freight_total,
            payment_total,
            main_payment_type,
            review_score,
            CASE WHEN review_score IS NULL THEN NULL               -- no review: not counted
                 WHEN review_score <= 2 THEN 1 ELSE 0 END          AS is_low_review,
            delivery_days,
            delay_days,
            CASE WHEN is_late THEN 1 WHEN NOT is_late THEN 0 END    AS is_late,
            CASE
                WHEN delay_days IS NULL THEN 'Not delivered'
                WHEN delay_days <= -8   THEN '1. 8+ days early'
                WHEN delay_days <= 0    THEN '2. 0-7 days early'
                WHEN delay_days <= 3    THEN '3. 1-3 days late'
                WHEN delay_days <= 7    THEN '4. 4-7 days late'
                WHEN delay_days <= 14   THEN '5. 8-14 days late'
                ELSE                         '6. 15+ days late'
            END                                                     AS delay_group,
            CASE
                WHEN delay_days IS NULL THEN 'Not delivered'
                WHEN delay_days <= 0    THEN 'Early or on time'
                ELSE                         'Late'
            END                                                     AS delay_status,
            CASE WHEN items_count > 1 THEN 'Multi-item' ELSE 'Single item' END AS order_type,
            -- Olist data is complete from Jan 2017 to Aug 2018; earlier/later months have very few orders
            CASE WHEN order_date >= '2017-01-01' AND order_date < '2018-09-01'
                 THEN 'Yes' ELSE 'No' END                             AS complete_month
        FROM gold.fact_orders_masked
    """,
    # One row per item: revenue by category and by seller state (no personal data)
    "order_items": """
        SELECT
            i.order_id,
            i.order_date,
            initcap(replace(p.category, '_', ' ')) AS category,
            s.state          AS seller_state,
            i.price,
            i.freight_value
        FROM gold.fact_order_items i
        JOIN gold.dim_product p ON p.product_id = i.product_id
        JOIN gold.dim_seller  s ON s.seller_id  = i.seller_id
    """,
    # One row per customer (masked): segments
    "customers": """
        SELECT customer_key, state, customer_segment, total_orders, first_order_at
        FROM gold.dim_customer_masked
    """,
    # LLM complaint categories (no review text, no IDs that identify a person)
    "complaints": """
        SELECT
            order_id,
            complaint_category,
            CASE complaint_category
                WHEN 'not_received'         THEN 'Never received'
                WHEN 'missing_items'        THEN 'Missing items'
                WHEN 'late_delivery'        THEN 'Late delivery'
                WHEN 'not_as_described'     THEN 'Not as described'
                WHEN 'wrong_product'        THEN 'Wrong product'
                WHEN 'service_issue'        THEN 'Seller / service issue'
                WHEN 'damaged_or_defective' THEN 'Damaged / defective'
                ELSE 'Other'
            END                         AS complaint_label,
            CASE
                WHEN complaint_category IN ('not_received', 'late_delivery', 'missing_items') THEN 'Delivery'
                WHEN complaint_category IN ('wrong_product', 'damaged_or_defective', 'not_as_described') THEN 'Product'
                WHEN complaint_category = 'service_issue' THEN 'Service'
                ELSE 'Other'
            END                         AS complaint_theme,
            review_score,
            customer_state,
            items_count,
            CASE WHEN is_late THEN 1 WHEN NOT is_late THEN 0 END AS is_late
        FROM gold.fact_review_complaints
    """,
    # Data quality: score per run, and every test result per run
    # (run_at exported as plain text 'YYYY-MM-DD HH:MM:SS' so Tableau reads it as a date-time)
    "dq_score_history": """
        SELECT to_char(run_at, 'YYYY-MM-DD HH24:MI:SS') AS run_at,
               'Run ' || lpad((row_number() OVER (ORDER BY run_at))::text, 2, '0') AS run_label,
               tests_total, tests_passed, tests_warned, tests_failed, dq_score
        FROM governance.dq_score_history
        ORDER BY run_at
    """,
    "dq_results": """
        SELECT to_char(run_at, 'YYYY-MM-DD HH24:MI:SS') AS run_at,
               test_name,
               CASE test_name
                   WHEN 'warn_orders_without_items'          THEN 'Orders with no items'
                   WHEN 'warn_product_without_category'      THEN 'Products with no category'
                   WHEN 'warn_payment_mismatch'              THEN 'Payment differs from price + freight'
                   WHEN 'warn_shipped_before_purchase'       THEN 'Shipped before purchase date'
                   WHEN 'warn_shipped_after_delivered'       THEN 'Shipped after delivery date'
                   WHEN 'warn_delivered_status_without_date' THEN 'Delivered status but no date'
                   WHEN 'not_null_dim_seller_latitude'       THEN 'Sellers with no location'
                   ELSE test_name
               END AS test_label,
               status, failing_rows, severity
        FROM governance.dq_results
        ORDER BY run_at, test_name
    """,
}


def main():
    load_dotenv()
    engine = create_engine(os.getenv("DATABASE_URL"),
                           connect_args={"connect_timeout": 15}, pool_pre_ping=True)
    os.makedirs(OUT_DIR, exist_ok=True)

    for name, sql in QUERIES.items():
        df = pd.read_sql(sql, engine).convert_dtypes()   # keeps 1 as 1 (not 1.0) when a column has blanks
        path = os.path.join(OUT_DIR, f"tableau_{name}.csv")
        df.to_csv(path, index=False)
        print(f"{name:18} {len(df):>8,} rows -> {path}")

    print("\nDone. In Tableau Public: File -> Open -> dashboards/Olist_Data_Platform.twb")


if __name__ == "__main__":
    main()
