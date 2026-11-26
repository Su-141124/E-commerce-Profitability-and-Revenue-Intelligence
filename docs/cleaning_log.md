# Cleaning log

| Rule | Rows affected | Action |
|---|---|---|
| Converted order_date and ship_date to real dates (month/day/year) | 0 | Range 2014-01-03 to 2017-12-30 |
| Rows with any missing value | 0 | Reported, none removed |
| Exact duplicate order lines (ignoring row_id) | 1 | Removed |
| Rows with sales <= 0 | 0 | Reported, kept |
| Rows with quantity <= 0 | 0 | Reported, kept |
| Rows with discount outside 0 to 1 | 0 | Reported, kept |
| Rows shipped before ordered | 0 | Reported, kept |
| Order lines with negative profit | 1,870 | KEPT on purpose (18.7% of lines) |
| Added discount_band, order_month, order_year | 0 | New columns |

## Before and after

| | Rows | Sales | Profit | Margin |
|---|---|---|---|---|
| Before | 9,994 | 2,297,201 | 286,397 | 12.47% |
| After | 9,993 | 2,296,919 | 286,409 | 12.47% |