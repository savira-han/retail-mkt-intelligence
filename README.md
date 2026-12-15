# Retail Marketing Intelligence

## Project Overview

Retail Marketing Intelligence is a business analytics project built to evaluate retail sales performance, product performance, customer purchasing behavior, and marketing campaign effectiveness.

The project uses the gold layer result of the [Retail Marketing Datamart](https://github.com/savira-han/retail-mkt-datamart) as data source. The datamart provides structured, validated, and business ready datasets, allowing this project to focus more on business analysis and translating data into actionable insights.

The objective is to understand business performance, identify significant patterns and trends, evaluate marketing activities, and provide data driven recommendations to support business decision.

## Analytical Scope

**1. Sales Performance**
Identify what drives revenue and how does it change over time, alongside its details.

**2. Product Performance**
Identify which products contribute to business performance (which product can explain the sales movement)

**3. Customer Insights**
Understand customer purchasing behavior and activities. With focus on exploration of household characteristics and their relationship with purchasing behavior, IF supported by available data.

**4. Campaign Effectiveness**
Discover and learn whether marketing campaigns influencing  customer behavior, IF supported by available data.

## Data Source

The project uses the **dunnhumby - The Complete Journey** dataset.

The analytical datasets are sourced from the gold layer of the Retail Marketing Datamart, which contains business ready tables for sales, product and promotional performance, and campaign funnel analysis.

[Source Project: Retail Marketing Datamart](https://github.com/savira-han/retail-mkt-datamart)

## Tools & Technologies

| Technology | Purpose |
|---|---|
| Python | Data ingestion and DuckDB connectivity |
| DuckDB | Analytical database and query engine |
| SQL | Business analysis, KPI calculations, and analytical queries |
| Tableau | Dashboard and visualization |
| Git / GitHub | Version control and project documentation |

## Project Workflow

1. **Data Ingestion** : Load the gold layer analytical datasets in CSV into the project database (in duckdb).
2. **Business Analysis** : Develop SQL queries to investigate business performance and answer relevant business questions. Starts with EDA. Creation of analytical table may need to be done if needed.
3. **Insight Development** : Interpret analytical findings and identify business implications.
4. **Dashboard Development** : Translate key metrics and findings into dashboards, which helps with the visualization.
5. **Business Recommendations** : Formulate evidence based recommendations based on the analysis exploration.

## Project Status
The README will be updated as the project develops, incorporating analytical findings, key insights, dashboard outputs, and final business recommendations.

![Alt text description](imgs/monthly-rev-trend.png)