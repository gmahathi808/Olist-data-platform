

import glob
import os
from datetime import datetime, timezone

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

RAW_DIR = "data/raw"
SCHEMA = "raw"

# Special case: this file does not follow the "olist_<name>_dataset.csv" pattern.
TABLE_NAME_OVERRIDES = {
    "product_category_name_translation.csv": "category_translation",
}


def table_name_from_file(filename):
    """olist_orders_dataset.csv -> orders, olist_order_items_dataset.csv -> order_items"""
    if filename in TABLE_NAME_OVERRIDES:
        return TABLE_NAME_OVERRIDES[filename]
    name = filename.replace(".csv", "")
    name = name.replace("olist_", "").replace("_dataset", "")
    # Match the table names used in the original SQLite project
    if name == "order_payments":
        return "payments"
    if name == "order_reviews":
        return "reviews"
    return name


def main():
    # 1. Connect. The password stays in .env, never in the code.
    load_dotenv()
    db_url = os.getenv("DATABASE_URL")
    if not db_url:
        raise SystemExit("DATABASE_URL not found. Check your .env file.")
    engine = create_engine(db_url, connect_args={"connect_timeout": 15})

    # 2. Create the raw schema (safe to run again: IF NOT EXISTS)
    with engine.begin() as conn:
        conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {SCHEMA}"))

    csv_files = sorted(glob.glob(os.path.join(RAW_DIR, "*.csv")))
    if not csv_files:
        raise SystemExit(f"No CSV files found in {RAW_DIR}/")

    log_rows = []
    run_time = datetime.now(timezone.utc)

    # 3. Load each CSV
    for path in csv_files:
        filename = os.path.basename(path)
        table = table_name_from_file(filename)
        print(f"Loading {filename} -> {SCHEMA}.{table} ...")

        # dtype=str keeps every value exactly as written in the file
        df = pd.read_csv(path, dtype=str)

        # 4. Audit columns: when it was loaded and from which file
        df["_loaded_at"] = run_time
        df["_source_file"] = filename

        # replace = drop and recreate, so re-running never creates duplicates
        df.to_sql(
            table,
            engine,
            schema=SCHEMA,
            if_exists="replace",
            index=False,
            chunksize=5000,  # 5000 rows x ~11 columns stays under Postgres's 65,535-parameter limit
            method="multi",
        )

        print(f"  done: {len(df):,} rows")
        log_rows.append(
            {"table_name": table, "source_file": filename,
             "row_count": len(df), "loaded_at": run_time}
        )

    # 5. Load log: append, so every run is kept as history
    pd.DataFrame(log_rows).to_sql(
        "load_log", engine, schema=SCHEMA, if_exists="append", index=False
    )

    print("\nAll tables loaded. Check them with: SELECT * FROM raw.load_log;")


if __name__ == "__main__":
    main()