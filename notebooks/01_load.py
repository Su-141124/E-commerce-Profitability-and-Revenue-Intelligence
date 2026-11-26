import pandas as pd, sqlite3, re

# 1. Read the raw CSV (latin-1 avoids encoding errors in this file)
df = pd.read_csv("data/raw/Sample - Superstore.csv", encoding="latin-1")
print("Shape (rows, columns):", df.shape)

# 2. Standardise column names: "Sub-Category" -> "sub_category"
df.columns = [re.sub(r"[^0-9a-z]+", "_", c.strip().lower()).strip("_") for c in df.columns]
print("Columns:", list(df.columns))

# 3. Save into a SQLite database as table orders_raw
with sqlite3.connect("data/clean/superstore.db") as con:
    df.to_sql("orders_raw", con, if_exists="replace", index=False)
    n = con.execute("SELECT COUNT(*) FROM orders_raw").fetchone()[0]
    s, p = con.execute("SELECT SUM(sales), SUM(profit) FROM orders_raw").fetchone()

print(f"Rows in database: {n:,}")
print(f"Total sales: {s:,.0f} | Total profit: {p:,.0f} | Margin: {p/s:.2%}")
