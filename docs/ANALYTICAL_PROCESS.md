# Business Metrics

## 1. Sales Performance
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

*Note: for calculation of sales metrics, these filters are used: total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0 to handle negative discount which assumed to be error value
```

---

### Analysis Flow & Dashboard Design
The flow of sales performance analysis and its dashboard design will follow this framework:
1. Sales Revenue Trend over Time 2024-2025 - what is the situation?
2. Annual Evaluation Metrics 2024 vs 2025 - what changes?
3. High Performing Period in 2025 (with details on diagnostic metrics explaining the high performance) - why success?
4. Low Performing Period in 2025 (with details on diagnostic metrics explaining the low performance) - why underperform?
5. Seasonal Detection - is it a pattern or something new?