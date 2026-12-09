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

-- -- find out the north star metrics, what column to use
-- SELECT
--     coalesce(sum(gross_sales_value)) gross_sales_value,
--     coalesce(sum(sales_value)) sales_value,
--     coalesce(sum(net_paid_amount)) net_paid_amount,
--     coalesce(sum(total_retail_disc_abs)) total_retail_disc_abs,
--     coalesce(sum(total_coupon_disc_abs)) total_coupon_disc_abs,
--     coalesce(sum(total_coupon_match_disc_abs)) total_coupon_match_disc_abs,
--     coalesce(sum(gross_sales_value)) - coalesce(sum(total_retail_disc_abs)) - coalesce(sum(total_coupon_disc_abs)) AS expected_after_all_disc,
--     coalesce(sum(sales_value)) - coalesce(sum(total_coupon_match_disc_abs)) AS expected_net_paid,
--     coalesce(sum(total_units)) total_units,
--     coalesce(sum(distinct_baskets)) total_baskets
-- FROM datamart.fact_sales_daily
-- WHERE total_coupon_disc_abs > 0 OR total_retail_disc_abs > 0

-- aggregate values
with daily_sales as
(
SELECT
    day_num,
    week_no,
    case when day_num between 1 and 365 then 'Year 1' else 'Year 2' end year_label,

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
)

select 
    year_label,
    sum(gross_revenue) gross_revenue,
    sum(net_revenue) net_revenue,
    sum(retailer_disc) retailer_disc,
    sum(manufacture_coupon) manufacture_coupon,
    sum(total_reduction) total_reduction,
    sum(total_units) total_units,
    sum(total_purchase) total_purchase,
    sum(gross_revenue)/sum(total_purchase) gross_basket_size,
    sum(total_purchase)/sum(total_units) unit_per_basket,
    sum(gross_revenue)/sum(total_units) gross_avg_price_per_unit
from 
    daily_sales
group by
    year_label
order by 1 asc