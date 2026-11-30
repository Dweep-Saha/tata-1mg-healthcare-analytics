import os
import re
import sqlite3
import pandas as pd

# Exact path to raw SQL and output tables folder (no extra folders created)
base_datasets_dir = r"D:\My Projects\tata-1mg-healthcare-analytics\datasets"
sql_path = os.path.join(base_datasets_dir, "raw", "tata1mg_db.sql")
out_dir = os.path.join(base_datasets_dir, "tables")

with open(sql_path, "r", encoding="utf-8") as f:
  raw_sql = f.read()

sql_clean = re.sub(
    r"DROP DATABASE IF EXISTS.*?;", "", raw_sql, flags=re.IGNORECASE
)
sql_clean = re.sub(
    r"CREATE DATABASE.*?;", "", sql_clean, flags=re.IGNORECASE
)
sql_clean = re.sub(
    r"USE\s+tata1mg_db\s*;", "", sql_clean, flags=re.IGNORECASE
)
sql_clean = re.sub(
    r"SET\s+FOREIGN_KEY_CHECKS\s*=\s*\d+\s*;",
    "",
    sql_clean,
    flags=re.IGNORECASE,
)
sql_clean = re.sub(
    r"START\s+TRANSACTION\s*;", "", sql_clean, flags=re.IGNORECASE
)
sql_clean = re.sub(r"COMMIT\s*;", "", sql_clean, flags=re.IGNORECASE)
sql_clean = re.sub(
    r"\)\s*ENGINE=InnoDB;", ");", sql_clean, flags=re.IGNORECASE
)
sql_clean = re.sub(
    r",\s*INDEX\s+\w+\s*\([^)]+\)", "", sql_clean, flags=re.IGNORECASE
)

conn = sqlite3.connect(":memory:")
conn.execute("PRAGMA foreign_keys = ON;")
conn.executescript(sql_clean)

fk_errors = conn.execute("PRAGMA foreign_key_check;").fetchall()
assert len(fk_errors) == 0, f"Foreign Key Error: {fk_errors}"

tables_order = [
    "cities",
    "customers",
    "products",
    "orders",
    "order_items",
    "lab_tests",
    "phlebotomists",
    "lab_bookings",
    "consultations",
]

date_cols = {
    "customers": ["signup_date"],
    "orders": ["order_datetime", "delivered_datetime"],
    "phlebotomists": ["joining_date"],
    "lab_bookings": ["booking_datetime"],
    "consultations": ["consult_datetime"],
}

for table in tables_order:
  df = pd.read_sql(f"SELECT * FROM {table};", conn)
  for col in date_cols.get(table, []):
    df[col] = pd.to_datetime(df[col])
  if table == "order_items":
    df["substituted_from_product_id"] = df["substituted_from_product_id"].astype(
        "Int64"
    )
  out_file = os.path.join(out_dir, f"{table}.xlsx")
  df.to_excel(out_file, index=False)
  print(f"Saved {table}.xlsx ({len(df)} rows)")

conn.close()
print("9 tables have been successfully created!")