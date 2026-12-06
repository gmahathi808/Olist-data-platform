-- ============================================================
-- ACCESS CONTROL (run ONCE in the Neon SQL Editor, before dbt run)
-- Creates an "analyst" role that can read ONLY the masked views.
-- ============================================================

-- 1. A group role for analysts (NOLOGIN = a permission group, not a user)
CREATE ROLE analyst NOLOGIN;

-- 2. Analysts may look inside the gold schema...
GRANT USAGE ON SCHEMA gold TO analyst;
-- Let the owner test as an analyst (needed for SET ROLE in the demo)
GRANT analyst TO CURRENT_USER;
-- 3. ...but get SELECT only on the masked views.
--    dbt re-applies these grants on every run (see the grants config
--    in dim_customer_masked.sql and fact_orders_masked.sql).
--    No grant on dim_customer or fact_orders = no access to raw PII.

-- ============================================================
-- DEMO: prove it works (run after dbt run)
-- ============================================================
-- SET ROLE analyst;
-- SELECT * FROM gold.dim_customer_masked LIMIT 5;   -- works
-- SELECT * FROM gold.dim_customer LIMIT 5;          -- ERROR: permission denied
-- RESET ROLE;
