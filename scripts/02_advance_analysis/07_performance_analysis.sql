/*
Performance Analysis
Compares each year's revenue against the previous year (LAG) to compute exact dollar variance and percentage growth.
*/

WITH yearly_performance AS (
    SELECT
        YEAR(order_date) AS order_year,
        SUM(sales_amount) AS current_sales,
        COUNT(DISTINCT order_number) AS current_orders
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(order_date)
)
SELECT
    order_year,
    current_sales,
    LAG(current_sales) OVER (ORDER BY order_year) AS previous_year_sales,
    current_sales - LAG(current_sales) OVER (ORDER BY order_year) AS yoy_sales_diff,
    ROUND(
        (current_sales - LAG(current_sales) OVER (ORDER BY order_year)) * 100.0
        / NULLIF(LAG(current_sales) OVER (ORDER BY order_year), 0),
        2
    ) AS yoy_growth_pct,
    current_orders
FROM yearly_performance
ORDER BY order_year;
