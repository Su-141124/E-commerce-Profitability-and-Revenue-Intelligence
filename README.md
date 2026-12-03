# Retail Profitability and Discount Analysis

**Which products lose money after discounts, and what should Merchandising change?**

![Dashboard](dashboard/screenshots/page1.png)

**In short:** Using the public Sample Superstore dataset (9,993 order lines, 2014 to 2017), I found that profit grew 89 percent but margin slipped in 2017. Discounts above 20 percent are the main cause. I recommend capping discounts at 20 percent and testing the cap in one region first.

**Tools:** SQL (SQLite), Python (pandas), Power BI

## The problem

I framed this as a business question. Imagine the VP of Merchandising at a retailer says that sales keep growing but profit does not. I wanted to check whether that is true, and if it is, find out where the money is going.

## What I found

- The claim is only partly true. From 2014 to 2017, revenue grew by about 52 percent and profit grew by about 89 percent. But the profit margin dropped from 13.4 percent in 2016 to 12.7 percent in 2017, so sales are now growing faster than profit.
- Discounts are the main reason. Sales with no discount earn a 29.5 percent margin. Once the discount goes above 20 percent, the margin turns negative, and all 933 sales with more than 40 percent off lost money.
- Sales discounted by more than 30 percent lost about 125K in total over the four years. That is 44 percent of the profit the company made overall. Without those losses, profit would have been around 411K instead of 286K.
- Tables, Bookcases and Supplies lose money overall, about 22.4K combined. But the products are not the real problem. Tables actually earn 9.6K when they are not heavily discounted, and they lose 27.3K when they are.
- Central is the weakest region with a 7.9 percent margin, compared with 12.47 percent for the whole company. Central gives an average discount of 24 percent, while West gives 10.9 percent, and 21.4 percent of Central sales are discounted by more than 30 percent.
- I also found 123 products that are in the top 20 percent for revenue but the bottom 20 percent for margin. They sell a lot and earn very little. The worst are the Cubify 3D printers, which lose up to 80 percent of what they bring in.

## What I would recommend

Cap discounts at 20 percent, starting with Central and with the Tables, Bookcases and Machines sub categories. About 97 percent of order lines with more than 20 percent off lose money.

Sales discounted by more than 30 percent lost about 125K across the four years in the data, which is about 31K a year on average and 44K in 2017. If those customers would still have bought at a normal price, the gain over the same period could be as high as 182K to 202K, but I treat that as an upper limit, not a promise.

## The data

I used the public Sample Superstore dataset from Kaggle (vivek468, superstore-dataset-final). It has 9,994 order lines from January 2014 to December 2017. I removed one exact duplicate row, which left 9,993. Everything I changed is listed in `docs/cleaning_log.md`.

## How I did it

1. Loaded the CSV into a SQLite database using Python and pandas.
2. Cleaned it by fixing the date columns, removing the duplicate and adding a discount band column.
3. Repeated the cleaning in SQL and checked that it matched the Python result exactly.
4. Wrote SQL queries to compare revenue, profit and margin by category, region and year.
5. Used NTILE window functions to find the busy but poor products, then grouped sales by discount size to measure the damage.
6. Built a three page report in Power BI.

## Files

- `sql/01_load.sql` checks that the data loaded correctly.
- `sql/02_clean.sql` repeats the cleaning in SQL and matches the Python result.
- `sql/03_analysis.sql` has the analysis queries.
- `notebooks/` has the Python scripts for loading and cleaning.
- `dashboard/` has the Power BI file and screenshots of each page.
- `docs/` has the cleaning log, data dictionary and assumptions.

## How to run

1. Install the requirements: `pip install -r requirements.txt`
2. From the project folder run `python notebooks/01_load.py`, then `python notebooks/02_clean.py`.
3. Run the files in `sql/` in any SQLite tool, in order, against `data/clean/superstore.db`.

## Limits

- This is observational data, so I can say discounts are strongly linked to losses, but I cannot prove they are the only cause. Product mix and shipping costs matter too, and shipping cost is not in the data.
- The 182K to 202K estimate assumes the same sales would happen at a normal margin, which is optimistic.
- A good next step would be a small test where one region caps discounts at 20 percent and we compare the results, including the effect on sales volume.
