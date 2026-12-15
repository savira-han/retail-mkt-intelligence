-- aggregate values
WITH date_sales AS (
    SELECT
        day_num,
        DATE '2024-01-01' + TO_DAYS(day_num - 1) AS sales_date,
        week_no,
        net_paid_amount,
        gross_sales_value,
        total_retail_disc_abs,
        total_coupon_match_disc_abs,
        total_coupon_disc_abs,
        total_units,
        distinct_baskets
    FROM datamart.fact_sales_daily
    WHERE total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0
)
SELECT
    sales_date,
    DATE_TRUNC('year', sales_date)::DATE AS sales_year,
    DATE_TRUNC('month', sales_date)::DATE AS sales_month,

    COALESCE(SUM(net_paid_amount), 0) AS net_revenue,
    COALESCE(SUM(gross_sales_value), 0) AS gross_revenue,

    COALESCE(SUM(total_retail_disc_abs), 0) + COALESCE(SUM(total_coupon_match_disc_abs), 0) AS retailer_disc,
    COALESCE(SUM(total_coupon_disc_abs), 0) AS manufacture_coupon,
    COALESCE(SUM(total_retail_disc_abs), 0) + COALESCE(SUM(total_coupon_match_disc_abs), 0) + COALESCE(SUM(total_coupon_disc_abs), 0) AS total_reduction,

    COALESCE(SUM(total_units), 0) AS total_units,
    COALESCE(SUM(distinct_baskets), 0) AS total_purchase,

    COALESCE(SUM(gross_sales_value), 0) / NULLIF(SUM(distinct_baskets), 0) AS gross_basket_size,
    COALESCE(SUM(distinct_baskets), 0) / NULLIF(SUM(total_units), 0) AS unit_per_basket,
    COALESCE(SUM(gross_sales_value), 0) / NULLIF(SUM(total_units), 0) AS gross_avg_price_per_unit

FROM date_sales
GROUP BY
    sales_date,
    sales_year,
    sales_month