from urllib.parse import quote_plus
import os
import pandas as pd
from sqlalchemy import create_engine


def load_tables_to_sql_server():
  """Load all 9 Tata 1mg Excel tables into the Tata1mgDB SQL Server database."""
  server = r"LAPTOP-PJNEDID3\SQLEXPRESS"
  database = "Tata1mgDB"
  tables_dir = r"D:\My Projects\tata-1mg-healthcare-analytics\datasets\tables"

  odbc_str = (
      "DRIVER={ODBC Driver 17 for SQL Server};"
      f"SERVER={server};"
      f"DATABASE={database};"
      "Trusted_Connection=yes;"
  )
  engine = create_engine(f"mssql+pyodbc:///?odbc_connect={quote_plus(odbc_str)}")

  tables_order = [
      "cities",
      "customers",
      "products",
      "lab_tests",
      "phlebotomists",
      "orders",
      "order_items",
      "lab_bookings",
      "consultations",
  ]

  for table_name in tables_order:
    excel_path = os.path.join(tables_dir, f"{table_name}.xlsx")
    df = pd.read_excel(excel_path)
    df.to_sql(table_name, con=engine, if_exists="replace", index=False)
    print(f"Loaded {table_name} -> {len(df)} rows")

  print("Successfully loaded all 9 tables into Tata1mgDB.")


if __name__ == "__main__":
  load_tables_to_sql_server()