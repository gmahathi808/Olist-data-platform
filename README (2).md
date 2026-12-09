# Olist Data Platform: Pipeline, Data Governance & Customer Analytics

An end-to-end data project on 100k real orders from **Olist**, a Brazilian e-commerce marketplace: a cloud data pipeline, automated data quality and governance, a model that predicts bad reviews, LLM-based complaint analysis, and a published Tableau dashboard.

**[View the live dashboard on Tableau Public](https://public.tableau.com/views/Olist_Data_PlatformDeliveryReviewsandDataQuality/1_BusinessOverview)**

---

## Key findings

| Finding | Number |
|---|---|
| Late orders get a 1-2 star review far more often | **62.4% vs 9.3%** for on-time orders (6.7x; chi-square p < 0.001) |
| Share of bad-review complaints about delivery (LLM-tagged) | **53%** (never received 25%, missing items 16%, late 12%) |
| Bad reviews avoided if late deliveries were eliminated | **~3,390 (-28%)** |
| Multi-item orders get more bad reviews | **26.7% vs 11.3%** for single-item orders |
| "Never received" complaints on orders marked *delivered* | **72%**: a delivery-status data issue |
| Low-review prediction model (random forest) | **ROC-AUC 0.76**; flags 43% of bad reviews by contacting the riskiest 10% of orders |
| Data quality score from 50+ automated tests | **86.8%**, with 7 known source-data issues tracked |

**What the data does *not* show:** customers whose first review was bad came back at the same rate (3.1%) as happy customers, so no repeat-revenue loss is claimed.

---

## Architecture

```mermaid
flowchart LR
    A[9 Olist CSVs<br/>Kaggle] -->|Python ingestion<br/>load_raw.py| B[(raw<br/>PostgreSQL on Neon)]
    B -->|dbt| C[(silver<br/>cleaned views)]
    C -->|dbt| D[(gold<br/>star schema)]
    D --> E[dbt tests<br/>data quality score]
    D --> F[Masked views<br/>analyst role]
    D --> G[Analysis + ML<br/>SciPy, scikit-learn, SHAP]
    C --> H[LLM tagging<br/>Google Gemini]
    H --> D
    F --> I[Tableau Public<br/>dashboard]
    E --> I
    J[GitHub Actions] -.runs on every push.-> E
```

**Layers**
- **Raw:** the CSVs loaded unchanged (all text), with `_loaded_at` / `_source_file` audit columns and a load log.
- **Silver (dbt views):** correct types, duplicate reviews removed (547 orders), Portuguese categories translated, misspelled source columns fixed.
- **Gold (dbt tables):** star schema with `fact_orders`, `fact_order_items`, `dim_customer`, `dim_product`, `dim_seller` and `dim_date`, plus an ML feature table and the LLM complaints table.

![Lineage graph](docs/lineage.png)

---

## Data governance

| Practice | How it is done |
|---|---|
| **Data quality tests** | 50+ dbt tests: unique and not-null keys, relationships, accepted values, revenue and row counts reconciled with raw. Errors stop the pipeline; warnings track known source issues. |
| **Quality score with history** | `governance/record_dq_results.py` saves every test result per run to `governance.dq_results` and `dq_score_history`. |
| **Known source issues found** | 166 orders shipped before purchase, 23 shipped after delivery, 249 payment mismatches, 775 orders with no items, 610 products with no category, 7 sellers with no location. |
| **Data dictionary and lineage** | Column descriptions in dbt `schema.yml`; lineage graph generated with `dbt docs`. |
| **Business glossary** | [`docs/glossary.md`](docs/glossary.md): fixed definitions (e.g. "late delivery" = arrived on a later calendar day than estimated) and a decision log. |
| **Ownership and PII** | [`docs/data_ownership.md`](docs/data_ownership.md): owner and PII flag per table. |
| **PII masking and access control** | Customer IDs hashed (MD5), city removed, zip cut to 2 digits in `*_masked` views; a Postgres `analyst` role can read only those views. The public dashboard uses masked data only. |
| **CI** | GitHub Actions rebuilds the models and runs all tests on every push. |
| **Secrets** | Credentials only in `.env` (git-ignored) and GitHub Secrets. |

---

## Analysis, ML and LLM

- **Statistics** ([`notebooks/day4_analysis_ml.ipynb`](notebooks/day4_analysis_ml.ipynb)): chi-square and Mann-Whitney tests of late delivery vs review score.
- **ML:** predicts which delivered orders will get a 1-2 star review, so customer service can contact them first. Logistic regression vs random forest vs a simple rule ("late = low review"), with class weighting for the 13% minority class and no leakage (only data known at delivery time). **SHAP** explains the drivers: delay, delivery time, number of items, freight cost and number of sellers.
- **LLM** ([`llm/tag_reviews.py`](llm/tag_reviews.py)): Google Gemini classifies 1,500 Portuguese low-review comments into 8 complaint categories with structured JSON output, batching, retries and resume support. A manual check of 20 random labels agreed on 19 (95%).
- **Business impact** ([`notebooks/day5_complaints_impact.ipynb`](notebooks/day5_complaints_impact.ipynb)): low reviews avoided by each fix, with the assumptions stated.

---

## Dashboard

[Open on Tableau Public](https://public.tableau.com/views/Olist_Data_PlatformDeliveryReviewsandDataQuality/1_BusinessOverview): 3 pages built from the masked gold layer.

| Business overview | Delivery & customer experience | Data quality |
|---|---|---|
| ![](docs/dashboard_overview.png) | ![](docs/dashboard_delivery.png) | ![](docs/dashboard_quality.png) |

---

## Tech stack

**Python** (Pandas, SQLAlchemy, SciPy, scikit-learn, SHAP) · **SQL** · **PostgreSQL** (Neon, cloud) · **dbt Core** · **Google Gemini API** · **Tableau** · **Git, GitHub Actions**

---

## Repository structure

```
olist-data-platform/
├── ingestion/load_raw.py          CSVs -> raw schema, with load log
├── dbt/
│   ├── models/silver/             cleaning (views)
│   ├── models/gold/               star schema, ML features, complaints, masked views
│   ├── models/**/schema.yml       data dictionary + tests
│   └── tests/                     custom data quality tests
├── governance/
│   ├── access_control.sql         analyst role
│   └── record_dq_results.py       data quality score history
├── llm/tag_reviews.py             Gemini complaint tagging
├── analysis/queries.sql           business SQL on the gold layer
├── notebooks/                     statistics, ML + SHAP, business impact
├── dashboards/                    Tableau workbook + export script
├── docs/                          glossary, ownership, lineage, screenshots
└── .github/workflows/dbt_ci.yml   CI: dbt build on every push
```

---

## How to run it

1. **Data:** download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) into `data/raw/`.
2. **Setup:**
   ```
   python -m venv venv
   venv\Scripts\activate            (Mac/Linux: source venv/bin/activate)
   pip install -r requirements.txt
   ```
3. **`.env` file** in the project folder:
   ```
   DATABASE_URL=postgresql://user:password@host/dbname?sslmode=require
   DBT_HOST=...   DBT_USER=...   DBT_PASSWORD=...   DBT_DBNAME=...
   GEMINI_API_KEY=...
   ```
4. **Run the pipeline:**
   ```
   python ingestion/load_raw.py
   (run governance/access_control.sql once in the database)
   .\load_env.ps1
   cd dbt && dbt build && cd ..
   python governance/record_dq_results.py
   python llm/tag_reviews.py
   cd dbt && dbt build && cd ..
   python dashboards/export_for_tableau.py
   ```
5. Open the notebooks in `notebooks/`, and the workbook in `dashboards/` with Tableau.

---

## Limitations and future work

- The analysis shows association, not proof of cause; the data covers 2016-2018 only.
- The LLM labels a sample of 1,500 low reviews, one main category each.
- **Future work:** Airflow for scheduled orchestration, Docker packaging, incremental loads with SCD Type 2 dimensions, and a full data catalog (e.g. OpenMetadata).

---

**Author:** Mahathi Gonella · B.Tech Electrical Engineering, NIT Rourkela · [GitHub](https://github.com/gmahathi808) · [Tableau Public](https://public.tableau.com/app/profile/mahathi.gonella)

*This project upgrades my earlier [Olist e-commerce analysis](https://github.com/gmahathi808/olist-ecommerce-analysis).*
