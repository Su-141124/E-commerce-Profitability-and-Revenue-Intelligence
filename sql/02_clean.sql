-- 02_clean.sql
-- Step 2: clean the data in SQL and check it against the table that notebooks/02_clean.py built.
-- Rules (same as docs/cleaning_log.md):
--   1. Convert order_date and ship_date from month/day/year text to ISO dates (YYYY-MM-DD)
--   2. Remove exact duplicate order lines (ignoring row_id)
--   3. Report validity problems but keep the rows
--   4. Keep negative-profit rows on purpose, because they are the subject of the analysis
--   5. Add discount_band, order_month and order_year
-- The result goes into orders_sql so the table "orders" made by Python is left untouched.

-- 2.1 Exact duplicate order lines, ignoring row_id (expect 1 extra copy)
SELECT SUM(extra_copies) AS duplicate_lines_removed
FROM (
  SELECT COUNT(*) - 1 AS extra_copies
  FROM orders_raw
  GROUP BY order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
           segment, country, city, state, postal_code, region, product_id, category,
           sub_category, product_name, sales, quantity, discount, profit
  HAVING COUNT(*) > 1
);

-- 2.2 Build the cleaned table
DROP TABLE IF EXISTS orders_sql;
CREATE TABLE orders_sql AS
WITH dedup AS (
  SELECT *
  FROM orders_raw
  WHERE row_id IN (
    SELECT MIN(row_id)
    FROM orders_raw
    GROUP BY order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
             segment, country, city, state, postal_code, region, product_id, category,
             sub_category, product_name, sales, quantity, discount, profit
  )
),
parts AS (
  -- split month/day/year text, for example 11/8/2016 -> 11, 8, 2016
  SELECT *,
         CAST(SUBSTR(order_date, 1, INSTR(order_date, '/') - 1) AS INTEGER) AS o_m,
         CAST(SUBSTR(SUBSTR(order_date, INSTR(order_date, '/') + 1), 1,
                     INSTR(SUBSTR(order_date, INSTR(order_date, '/') + 1), '/') - 1) AS INTEGER) AS o_d,
         CAST(SUBSTR(SUBSTR(order_date, INSTR(order_date, '/') + 1),
                     INSTR(SUBSTR(order_date, INSTR(order_date, '/') + 1), '/') + 1) AS INTEGER) AS o_y,
         CAST(SUBSTR(ship_date, 1, INSTR(ship_date, '/') - 1) AS INTEGER) AS s_m,
         CAST(SUBSTR(SUBSTR(ship_date, INSTR(ship_date, '/') + 1), 1,
                     INSTR(SUBSTR(ship_date, INSTR(ship_date, '/') + 1), '/') - 1) AS INTEGER) AS s_d,
         CAST(SUBSTR(SUBSTR(ship_date, INSTR(ship_date, '/') + 1),
                     INSTR(SUBSTR(ship_date, INSTR(ship_date, '/') + 1), '/') + 1) AS INTEGER) AS s_y
  FROM dedup
)
SELECT row_id, order_id,
       PRINTF('%04d-%02d-%02d', o_y, o_m, o_d) AS order_date,
       PRINTF('%04d-%02d-%02d', s_y, s_m, s_d) AS ship_date,
       ship_mode, customer_id, customer_name, segment, country, city, state, postal_code,
       region, product_id, category, sub_category, product_name,
       sales, quantity, discount, profit,
       CASE WHEN discount = 0   THEN 'a. No discount'
            WHEN discount <= 0.2 THEN 'b. Up to 20%'
            WHEN discount <= 0.4 THEN 'c. 20 to 40%'
            ELSE                      'd. Above 40%' END AS discount_band,
       PRINTF('%04d-%02d', o_y, o_m) AS order_month,
       o_y                           AS order_year
FROM parts;

-- 2.3 Validity checks on the cleaned table (expect 0 for all four; rows would be reported, not removed)
SELECT SUM(sales <= 0)                       AS sales_zero_or_less,
       SUM(quantity <= 0)                    AS quantity_zero_or_less,
       SUM(discount < 0 OR discount > 1)     AS discount_out_of_range,
       SUM(ship_date < order_date)           AS shipped_before_ordered
FROM orders_sql;

-- 2.4 Negative-profit lines are kept on purpose (expect 1,870 lines, 18.7% of all lines)
SELECT SUM(profit < 0)                              AS loss_making_lines,
       ROUND(SUM(profit < 0) * 100.0 / COUNT(*), 1) AS pct_of_lines
FROM orders_sql;

-- 2.5 Before and after (expect 9,994 -> 9,993 rows, margin unchanged at 12.47%)
SELECT 'before' AS stage, COUNT(*) AS rows_, ROUND(SUM(sales), 0) AS sales,
       ROUND(SUM(profit), 0) AS profit, ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS margin_pct
FROM orders_raw
UNION ALL
SELECT 'after', COUNT(*), ROUND(SUM(sales), 0), ROUND(SUM(profit), 0),
       ROUND(SUM(profit) * 100.0 / SUM(sales), 2)
FROM orders_sql;

-- 2.6 Reconcile with the table built by Python (notebooks/02_clean.py).
--     Every column that Python derived should match; expect 0 mismatching lines.
SELECT COUNT(*) AS lines_that_differ
FROM orders_sql s
JOIN orders o ON o.order_id = s.order_id AND o.product_id = s.product_id AND o.row_id = s.row_id
WHERE s.order_date    <> o.order_date
   OR s.ship_date     <> o.ship_date
   OR s.discount_band <> o.discount_band
   OR s.order_month   <> o.order_month
   OR s.order_year    <> o.order_year
   OR ABS(s.sales - o.sales) > 0.0001
   OR ABS(s.profit - o.profit) > 0.0001;

-- 2.7 Same row count in both tables (expect 9,993 and 9,993)
SELECT (SELECT COUNT(*) FROM orders_sql) AS rows_in_sql_table,
       (SELECT COUNT(*) FROM orders)     AS rows_in_python_table;
