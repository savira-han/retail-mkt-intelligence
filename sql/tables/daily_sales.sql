SELECT
    day_num,
    week_no,

    coalesce(sum(net_paid_amount)) net_revenue,
    coalesce(sum(gross_sales_value)) gross_revenue,

    coalesce(sum(total_retail_disc_abs))+coalesce(sum(total_coupon_match_disc_abs)) retailer_disc,
    coalesce(sum(total_coupon_disc_abs)) manufacture_coupon,
    coalesce(sum(total_retail_disc_abs))+coalesce(sum(total_coupon_match_disc_abs))+coalesce(sum(total_coupon_disc_abs)) total_reduction,

    coalesce(sum(total_units)) total_units,
    coalesce(sum(distinct_baskets)) total_purchase,

    coalesce(sum(gross_sales_value))/coalesce(sum(distinct_baskets)) gross_basket_size,
    coalesce(sum(distinct_baskets))/coalesce(sum(total_units)) unit_per_basket,
    coalesce(sum(gross_sales_value))/coalesce(sum(total_units)) gross_avg_price_per_unit


FROM datamart.fact_sales_daily
WHERE total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0

group by 1,2

limit 10