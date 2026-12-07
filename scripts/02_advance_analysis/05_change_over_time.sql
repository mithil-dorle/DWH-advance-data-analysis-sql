/*
Yearly & Monthly Sales Trends
Calculates overall annual volume and monthly seasonality to identify peak and off-peak months.
*/

-- A. Yearly Sales & Customer Overview
SELECT
    YEAR(order_date) AS order_year,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT customer_key) AS active_customers
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY order_year;

-- B. Monthly Seasonality Trend (SQL Server 2022+)
SELECT
    DATETRUNC(month, order_date) AS order_month,
    DATENAME(month, order_date) AS month_name,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT order_number) AS total_orders,
    COUNT(DISTINCT customer_key) AS active_customers
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date), DATENAME(month, order_date)
ORDER BY order_month;
