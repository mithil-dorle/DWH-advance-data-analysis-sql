/*Measures Exploration 
Generates a unified executive KPI summary table (UNION ALL) 
*/

-- Unified Key Business Metrics Report
SELECT 'Total Sales' AS measure_name, CAST(SUM(sales_amount) AS DECIMAL(18, 2)) AS measure_value 
FROM gold.fact_sales
UNION ALL
SELECT 'Total Units Sold', CAST(SUM(quantity) AS DECIMAL(18, 2)) 
FROM gold.fact_sales
UNION ALL
SELECT 'Average Selling Price', ROUND(AVG(CAST(price AS DECIMAL(18, 2))), 2) 
FROM gold.fact_sales
UNION ALL
SELECT 'Total Orders', CAST(COUNT(DISTINCT order_number) AS DECIMAL(18, 2)) 
FROM gold.fact_sales
UNION ALL
SELECT 'Total Catalog Products', CAST(COUNT(DISTINCT product_key) AS DECIMAL(18, 2)) 
FROM gold.dim_products
UNION ALL
SELECT 'Active Sold Products', CAST(COUNT(DISTINCT product_key) AS DECIMAL(18, 2)) 
FROM gold.fact_sales
UNION ALL
SELECT 'Total Registered Customers', CAST(COUNT(DISTINCT customer_key) AS DECIMAL(18, 2)) 
FROM gold.dim_customers
UNION ALL
SELECT 'Active Ordering Customers', CAST(COUNT(DISTINCT customer_key) AS DECIMAL(18, 2)) 
FROM gold.fact_sales;
