# Data Information

## List of tables used
This tables came from the previous project, has been cleaned and processed. Then ingested to database (retailmkt.db) using duckDB via python.

| table_schema | table_name | description |
|---|---|---|
| datamart | agg_sales_weekly | weekly sales performance table |
| datamart | fact_campaign_funnel | campaign table |
| datamart | fact_product_promo_weekly | product promo table |
| datamart | fact_sales_daily | daily sales performance table |

## Health Check
As basic health check, below is the list of details observed from each datamart table:
1. Row counts & date coverage
2. Grain, primary keys
3. Numeric distributions
4. Categorical sanity
5. Reconciliation against source (check total revenue, and count rows in this table vs the actual source)

Here is the summary after running table_information.sql:

| table_name | countrows | min_date_in_table | max_date_in_table | grain | total_revenue_sales |
| :--- | :---: | :---: | :---: | :---: | :---: |
| agg_sales_weekly | 13939 | 1 | 711 | 13922 | 8057463.0 |
| fact_sales_daily | 71569 | 1 | 711 | 71545 | 8057463.0 |
| fact_product_promo_weekly | 2370784 | 1 | 102 | 2370784 | 8057463.0 |
| fact_campaign_funnel | 30 | 224 | 719 | 30 | 30 campaigns |

Based on the result above, it is concluded that the total count rows in this data is exactly the same with the source, total sales value (sales revenue) is also tally on all tables. Meaning, the datamart used in this analysis follows the source of truth. 

In terms of date coverage, 
- agg_sales_weekly table is aligned with fact_sales_daily, covering the whole timeline from day 1 to 711.
- fact_product_promo_weekly, shows number as week_no instead of day, meaning it covers 1-102 weeks, which converts to 102 x 7 = 714 days.
- fact_campaign_funnel timeline starts at 224 because it covers a new targeted direct mail campaign effort (basically, new campaign) (*Note: Day 1-223 data in other table will preserve as baseline without this new campaign marketing effort*). The timeline itself covers up to day 719 because the final campaign expiration date extend past the transaction cutoff (transaction data itself stops at day 711).

## SQL Files
There are two kinds of SQL file group:
1. Analytics Table (saved under sql/analytics)
2. Exploration (saved under sql/exploration)

Both folder as self explanatory. To make it clear, the difference is, "analytics" table shows the final output that is used as the source of analysis and dashboard (which includes final transformation of the table). Exploration table just show the process of finding metrics or measurement used for the analysis (which then will be used in analytical tables).

For the purpose of the dashboard, I created an SQL Runner that will save the output of analytical tale to CSV, so that later the CSV can directly be used in the dashboard. It is in src/sql_runner_csv.py and is run the same way as src/sql_runner.py with CSV saved under data/analytical_csv

Example usage:
write this on your terminal to save the sales_performance.sql as CSV
`python src/sql_runner_csv.py sql/analytics/sales_performance.sql`
after running it, you will have the result in data/analytical_csv/sales_performance.csv

### Sales Performance
The final form of sales performance data is written in sql/analytics/sales_performance.sql
with details:
- Aggregated daily in date format YYYY-MM-DD, with assumption being: `day_num = 1` is equal to `2024-01-01`
- Added month_sales and year_sales column as additional granularity for the analysis purpose
- Metrics used is as explored on sql/exploration/sales_metrics_exploration.sql and the details of revenue driver tree in `ANALYTICAL_PROCESS.md`