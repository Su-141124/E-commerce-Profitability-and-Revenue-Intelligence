import pandas as pd, sqlite3

DB = "data/clean/superstore.db"
with sqlite3.connect(DB) as con:
    df = pd.read_sql_query("SELECT * FROM orders_raw", con)

log = []
def note(rule, rows, action):
    log.append((rule, int(rows), action))

n_start = len(df)
sales_start, profit_start = df["sales"].sum(), df["profit"].sum()

# ---------- PROFILE ----------
print("=== PROFILE ===")
print(pd.DataFrame({"dtype": df.dtypes.astype(str),
                    "nulls": df.isna().sum(),
                    "unique": df.nunique()}))

# ---------- RULE 1: convert dates ----------
df["order_date"] = pd.to_datetime(df["order_date"], format="%m/%d/%Y")
df["ship_date"]  = pd.to_datetime(df["ship_date"],  format="%m/%d/%Y")
print("\nOrder date range:", df["order_date"].min().date(), "to", df["order_date"].max().date())
note("Converted order_date and ship_date to real dates (month/day/year)", 0,
     f"Range {df['order_date'].min().date()} to {df['order_date'].max().date()}")

# ---------- RULE 2: missing values (report only) ----------
n_null = df.isna().any(axis=1).sum()
note("Rows with any missing value", n_null, "Reported, none removed")

# ---------- RULE 3: duplicate order lines (ignoring row_id) ----------
cols = [c for c in df.columns if c != "row_id"]
n_dup = df.duplicated(subset=cols).sum()
df = df.drop_duplicates(subset=cols)
note("Exact duplicate order lines (ignoring row_id)", n_dup, "Removed")

# ---------- RULE 4: validity checks (report only) ----------
note("Rows with sales <= 0", (df["sales"] <= 0).sum(), "Reported, kept")
note("Rows with quantity <= 0", (df["quantity"] <= 0).sum(), "Reported, kept")
note("Rows with discount outside 0 to 1", ((df["discount"] < 0) | (df["discount"] > 1)).sum(), "Reported, kept")
note("Rows shipped before ordered", (df["ship_date"] < df["order_date"]).sum(), "Reported, kept")

# ---------- RULE 5: negative profit is the story ----------
neg = (df["profit"] < 0).sum()
note("Order lines with negative profit", neg, f"KEPT on purpose ({neg/len(df):.1%} of lines)")

# ---------- DERIVED COLUMNS ----------
df["discount_band"] = pd.cut(df["discount"], [-0.01, 0, 0.2, 0.4, 1.0],
    labels=["a. No discount", "b. Up to 20%", "c. 20 to 40%", "d. Above 40%"]).astype(str)
df["order_month"] = df["order_date"].dt.strftime("%Y-%m")
df["order_year"]  = df["order_date"].dt.year
note("Added discount_band, order_month, order_year", 0, "New columns")

# store dates as ISO text so SQLite and Power BI read them cleanly
df["order_date"] = df["order_date"].dt.strftime("%Y-%m-%d")
df["ship_date"]  = df["ship_date"].dt.strftime("%Y-%m-%d")

# ---------- SAVE ----------
with sqlite3.connect(DB) as con:
    df.to_sql("orders", con, if_exists="replace", index=False)
df.to_csv("data/clean/orders_clean.csv", index=False)

sales_end, profit_end = df["sales"].sum(), df["profit"].sum()

# ---------- WRITE CLEANING LOG ----------
lines = ["# Cleaning log", "",
         "| Rule | Rows affected | Action |", "|---|---|---|"]
lines += [f"| {r} | {n:,} | {a} |" for r, n, a in log]
lines += ["", "## Before and after", "",
          "| | Rows | Sales | Profit | Margin |", "|---|---|---|---|---|",
          f"| Before | {n_start:,} | {sales_start:,.0f} | {profit_start:,.0f} | {profit_start/sales_start:.2%} |",
          f"| After | {len(df):,} | {sales_end:,.0f} | {profit_end:,.0f} | {profit_end/sales_end:.2%} |"]
with open("docs/cleaning_log.md", "w", encoding="utf-8") as f:
    f.write("\n".join(lines))

print("\n=== CLEANING LOG ===")
for r, n, a in log:
    print(f"{n:>6,}  {r}  ->  {a}")
print(f"\nBefore: {n_start:,} rows | sales {sales_start:,.0f} | profit {profit_start:,.0f}")
print(f"After : {len(df):,} rows | sales {sales_end:,.0f} | profit {profit_end:,.0f} | margin {profit_end/sales_end:.2%}")
print("\nSaved: table 'orders' in superstore.db, data/clean/orders_clean.csv, docs/cleaning_log.md")
