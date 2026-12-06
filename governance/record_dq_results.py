"""
record_dq_results.py - saves the result of every dbt test to the database.

Run from the project folder AFTER `dbt build` or `dbt test`:
    python governance/record_dq_results.py

It reads dbt/target/run_results.json and APPENDS one row per test to
governance.dq_results, so you keep a history of data quality over time.
The data quality score = % of tests that passed.
"""

import json
import os
from datetime import datetime, timezone

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

RESULTS_FILE = os.path.join("dbt", "target", "run_results.json")


def main():
    load_dotenv()
    db_url = os.getenv("DATABASE_URL")
    if not db_url:
        raise SystemExit("DATABASE_URL not found. Check your .env file.")

    if not os.path.exists(RESULTS_FILE):
        raise SystemExit(f"{RESULTS_FILE} not found. Run `dbt build` first.")

    with open(RESULTS_FILE, encoding="utf-8") as f:
        results = json.load(f)

    run_at = datetime.now(timezone.utc)
    rows = []
    for r in results["results"]:
        if not r["unique_id"].startswith("test."):
            continue  # skip models, keep only tests
        # unique_id looks like: test.olist.unique_fact_orders_order_id.abc123
        test_name = r["unique_id"].split(".")[2]
        rows.append({
            "run_at": run_at,
            "test_name": test_name,
            "status": r["status"],            # pass / warn / fail / error / skipped
            "failing_rows": r.get("failures") or 0,
            "severity": "warn" if test_name.startswith("warn_") or r["status"] == "warn" else "error",
        })

    if not rows:
        raise SystemExit("No test results found. Did you run `dbt build` or `dbt test`?")

    df = pd.DataFrame(rows)
    total = len(df)
    passed = int((df["status"] == "pass").sum())
    score = round(100 * passed / total, 1)

    engine = create_engine(db_url, connect_args={"connect_timeout": 15})
    with engine.begin() as conn:
        conn.execute(text("CREATE SCHEMA IF NOT EXISTS governance"))
    df.to_sql("dq_results", engine, schema="governance", if_exists="append", index=False)

    summary = pd.DataFrame([{
        "run_at": run_at, "tests_total": total, "tests_passed": passed,
        "tests_warned": int((df["status"] == "warn").sum()),
        "tests_failed": int(df["status"].isin(["fail", "error"]).sum()),
        "dq_score": score,
    }])
    summary.to_sql("dq_score_history", engine, schema="governance", if_exists="append", index=False)

    print(f"Recorded {total} tests. Passed: {passed}. Data quality score: {score}%")
    for _, row in df[df["status"] != "pass"].iterrows():
        print(f"  {row['status'].upper():5}  {row['test_name']}  ({row['failing_rows']} rows)")


if __name__ == "__main__":
    main()
