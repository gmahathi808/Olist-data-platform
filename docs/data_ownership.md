# Data Ownership and Classification

Who is responsible for each table, and how sensitive it is.

| Table | Layer | Owner | Contains PII | Who can read it |
|---|---|---|---|---|
| `raw.*` | Raw | Data Engineering | Yes (customer IDs, zip, city) | Data Engineering only |
| `silver.*` | Silver | Data Engineering | Yes | Data Engineering only |
| `gold.fact_orders` | Gold | Data Engineering | Yes (customer ID) | Data Engineering |
| `gold.fact_order_items` | Gold | Data Engineering | No | Data Engineering |
| `gold.dim_customer` | Gold | Customer Analytics | Yes (customer ID, city, zip) | Data Engineering |
| `gold.dim_product` | Gold | Catalog team | No | Data Engineering |
| `gold.dim_seller` | Gold | Seller operations | No | Data Engineering |
| `gold.dim_date` | Gold | Data Engineering | No | Data Engineering |
| `gold.dim_customer_masked` | Gold | Data Governance | No (ID hashed, city removed, zip shortened) | `analyst` role |
| `gold.fact_orders_masked` | Gold | Data Governance | No (ID hashed) | `analyst` role |
| `governance.dq_results` | Governance | Data Governance | No | Everyone |

## PII handling

- **What counts as PII here:** `customer_unique_id`, `customer_id`, city and zip prefix. Olist already anonymised the public dataset; the project treats these fields as personal data to demonstrate the practice.
- **Masking:** analysts read only the `*_masked` views. The customer ID is replaced by an MD5 hash (joins still work), city is removed, and the zip is cut to its first 2 digits.
- **Access:** the `analyst` role has `SELECT` on the masked views only (`governance/access_control.sql`). dbt re-applies these grants on every run.
- **Secrets:** database credentials live in `.env` locally and in GitHub Secrets for CI; never in code.
