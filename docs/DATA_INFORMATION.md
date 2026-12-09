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

## Business Metrics

### 1. Sales Performance
Based on fact_sales_daily table, I decided to make waterfall metrics (diagnostics metrics) to identify what drives net revenue, track how performance changes over time, and isolate whether revenue movements come from customer traffic, basket composition, item pricing, or promotional reductions.

---

### North Star Metric & Revenue Driver Tree

**North Star Metric:** **Net Revenue (`net_paid_amount`)**, representing actual customer out-of-pocket spend after all retailer and manufacturer reductions.

Every movement in Net Revenue decomposes mathematically into two layers:

1. **Gross-to-Net Bridge:**
   $$\text{Net Revenue} = \text{Gross Revenue} - \text{Total Reductions}$$

2. **Gross Demand Decomposition:**
   $$\text{Gross Revenue} = \text{Total Purchases} \times \text{Units per Basket} \times \text{Gross Avg Price per Unit}$$

```text
Net Revenue (net_paid_amount)
├── Gross Revenue (gross_sales_value)
│   ├── Total Purchases (distinct_baskets)
│   └── Gross Monetary Basket Size (gross_sales_value / distinct_baskets)
│       ├── Units per Basket (total_units / distinct_baskets)
│       └── Gross Avg Price per Unit (gross_sales_value / total_units)
└── Total Reductions
    ├── Retailer Discounts (total_retail_disc_abs + total_coupon_match_disc_abs)
    └── Manufacturer Coupons (total_coupon_disc_abs)

*Note: for calculation of sales metrics, these filters are used: total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0 to handle negative discount which assumed to be error value*