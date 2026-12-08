-- describe datamart.fact_sales_daily

-- select 
--     coalesce(sum(sales_value)) sales_values,
--     coalesce(sum(gross_sales_value)) gross_sales,
--     coalesce(sum(net_paid_amount)) net_paid_amount,
--     coalesce(sum(total_retail_disc_abs)) total_retail_disc_abs,
--     coalesce(sum(total_coupon_disc_abs)) total_coupon_disc_abs,
--     coalesce(sum(total_units)) total_units,
--     coalesce(sum(total_line_items)) total_line_items

-- from 
--     datamart.fact_sales_daily

-- find out the north star metrics, what column to use
SELECT
    coalesce(sum(gross_sales_value)) gross_sales_value,
    coalesce(sum(sales_value)) sales_value,
    coalesce(sum(net_paid_amount)) net_paid_amount,
    coalesce(sum(total_retail_disc_abs)) total_retail_disc_abs,
    coalesce(sum(total_coupon_disc_abs)) total_coupon_disc_abs,
    coalesce(sum(total_coupon_match_disc_abs)) total_coupon_match_disc_abs,
    coalesce(sum(gross_sales_value)) - coalesce(sum(total_retail_disc_abs)) - coalesce(sum(total_coupon_disc_abs)) AS expected_after_all_disc,
    coalesce(sum(sales_value)) - coalesce(sum(total_coupon_match_disc_abs)) AS expected_net_paid,
    coalesce(sum(total_units)) total_units,
    coalesce(sum(distinct_baskets)) total_baskets
FROM datamart.fact_sales_daily
WHERE total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0

