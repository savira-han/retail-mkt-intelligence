-- list of tables
-- SELECT table_schema, table_name, table_type
-- FROM information_schema.tables
-- where table_schema = 'datamart'
-- ORDER BY table_name;

-- check row counts and date coverage for all tables 
SELECT 
    first('agg_sales_weekly') as table_name, 
    count(*) countrows, 
    min(week_start_day) min_date_in_table, 
    max(week_end_day) max_date_in_table,
    count(distinct concat(week_no,store_id)) grain,
    coalesce(round(sum(sales_value))) total_revenue_sales
from 
    datamart.agg_sales_weekly

union all

SELECT 
    first('fact_sales_daily'), 
    count(*), 
    min(day_num), 
    max(day_num),
    count(distinct concat(day_num, store_id)) grain,
    coalesce(round(sum(sales_value)))
from 
    datamart.fact_sales_daily

union all

select 
    first('fact_product_promo_weekly'), 
    count(*), 
    min(week_no), 
    max(week_no),
    count(distinct concat(week_no, store_id, product_id)) grain,
    coalesce(round(sum(sales_value)))
from 
    datamart.fact_product_promo_weekly

union all

select 
    first('fact_campaign_funnel'), 
    count(*), 
    min(start_day), 
    max(end_day),
    count(distinct campaign_id) grain,
    count(distinct campaign_id) || ' campaigns'
from 
    datamart.fact_campaign_funnel