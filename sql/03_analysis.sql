-- 3.1 Overall check (lines, orders, revenue, profit, margin, average order value)
SELECT COUNT(*) AS order_lines,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),2) AS margin_pct,
       ROUND(SUM(sales)/COUNT(DISTINCT order_id),2) AS avg_order_value
FROM orders;

-- 3.2 Profit by category and sub-category (Tables, Bookcases, Supplies lose money)
SELECT category, sub_category,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),1) AS margin_pct
FROM orders
GROUP BY category, sub_category
ORDER BY profit ASC;

-- 3.3 Revenue, profit and margin by region (Central has the lowest margin, 7.9%)
SELECT region,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),1) AS margin_pct
FROM orders
GROUP BY region
ORDER BY margin_pct ASC;

-- 3.4 Revenue, profit and margin by year (margin peaked 2016, fell in 2017)
SELECT order_year,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),1) AS margin_pct
FROM orders
GROUP BY order_year
ORDER BY order_year;

-- 3.5 "Busy but poor" products: top 20% revenue, bottom 20% margin (3D printers, laser printer, tables lose the most)
WITH p AS (
  SELECT product_name, sub_category,
         SUM(sales) AS revenue,
         SUM(profit) AS profit,
         SUM(profit)*1.0/NULLIF(SUM(sales),0) AS margin
  FROM orders
  GROUP BY product_name, sub_category
),
r AS (
  SELECT *,
         NTILE(5) OVER (ORDER BY revenue DESC) AS revenue_quintile,
         NTILE(5) OVER (ORDER BY margin ASC)   AS margin_quintile_low_first
  FROM p
)
SELECT product_name, sub_category,
       ROUND(revenue,0) AS revenue,
       ROUND(profit,0) AS profit,
       ROUND(margin*100,1) AS margin_pct
FROM r
WHERE revenue_quintile = 1 AND margin_quintile_low_first = 1
ORDER BY profit ASC;

-- 3.6 Margin by discount band (does margin fall as discounts rise?)
SELECT discount_band,
       COUNT(*) AS lines,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),1) AS margin_pct,
       ROUND(AVG(CASE WHEN profit < 0 THEN 1.0 ELSE 0 END)*100,1) AS pct_loss_lines
FROM orders
GROUP BY discount_band
ORDER BY discount_band;

-- 3.7 Discount behaviour by region (is Central discounting more?)
SELECT region,
       ROUND(AVG(discount)*100,1) AS avg_discount_pct,
       ROUND(AVG(CASE WHEN discount > 0.3 THEN 1.0 ELSE 0 END)*100,1) AS pct_lines_over_30,
       ROUND(SUM(profit)*100.0/SUM(sales),1) AS margin_pct
FROM orders
GROUP BY region
ORDER BY margin_pct;

-- 3.8 Profit leak: what lines with discount above 30% lost vs what they'd earn at a normal margin
WITH hi AS (SELECT SUM(sales) AS s, SUM(profit) AS p FROM orders WHERE discount > 0.3),
base_a AS (SELECT SUM(profit)*1.0/SUM(sales) AS m FROM orders WHERE discount = 0),
base_b AS (SELECT SUM(profit)*1.0/SUM(sales) AS m FROM orders WHERE discount <= 0.2)
SELECT ROUND(hi.s,0) AS revenue_over_30pct,
       ROUND(hi.p,0) AS actual_profit,
       ROUND(hi.s*base_b.m - hi.p,0) AS leak_low_estimate,
       ROUND(hi.s*base_a.m - hi.p,0) AS leak_high_estimate
FROM hi, base_a, base_b;

-- 3.9 Heavily discounted lines (over 30%) vs the rest, by sub-category: Tables earn +9.6K without heavy discounts but lose 27.3K with them.
SELECT sub_category,
       COUNT(*) AS lines,
       ROUND(AVG(CASE WHEN discount > 0.3 THEN 1.0 ELSE 0 END)*100,1) AS pct_lines_over_30,
       ROUND(SUM(CASE WHEN discount > 0.3 THEN profit ELSE 0 END),0) AS profit_over_30,
       ROUND(SUM(CASE WHEN discount <= 0.3 THEN profit ELSE 0 END),0) AS profit_30_or_less
FROM orders
GROUP BY sub_category
ORDER BY profit_over_30 ASC;

