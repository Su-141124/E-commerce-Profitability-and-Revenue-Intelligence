-- 01_load.sql
-- Step 1: check that the raw Superstore CSV loaded correctly into SQLite.
-- The load itself is done in Python (notebooks/01_load.py uses pandas to_sql)
-- and creates the table orders_raw. These queries confirm nothing was lost.

-- 1.1 Row count and headline totals (expect 9,994 rows, sales about 2,297,201, profit about 286,397)
SELECT COUNT(*)                                  AS order_lines,
       ROUND(SUM(sales), 0)                      AS total_sales,
       ROUND(SUM(profit), 0)                     AS total_profit,
       ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS margin_pct
FROM orders_raw;

-- 1.2 How many distinct orders, customers and products are there?
SELECT COUNT(DISTINCT order_id)    AS orders,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT product_id)  AS products
FROM orders_raw;

-- 1.3 Missing values in the columns the analysis depends on (expect 0 everywhere)
SELECT SUM(order_id     IS NULL) AS null_order_id,
       SUM(order_date   IS NULL) AS null_order_date,
       SUM(region       IS NULL) AS null_region,
       SUM(sub_category IS NULL) AS null_sub_category,
       SUM(sales        IS NULL) AS null_sales,
       SUM(discount     IS NULL) AS null_discount,
       SUM(profit       IS NULL) AS null_profit
FROM orders_raw;

-- 1.4 Dates are stored as text in month/day/year form (for example 11/8/2016).
--     Check every value has that shape before converting them in 02_clean.sql (expect 0 bad rows).
SELECT COUNT(*) AS bad_date_format
FROM orders_raw
WHERE order_date NOT LIKE '%/%/%'
   OR ship_date  NOT LIKE '%/%/%';

-- 1.5 Look at a few rows
SELECT * FROM orders_raw LIMIT 5;
