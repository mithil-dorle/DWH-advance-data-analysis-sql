/*
===============================================================================
                              ADVANCE ANALYSIS
===============================================================================
This script provides the overview of the data with:    
    - Change over time analysis
    - cumulative analysis
    - performance analysis
    - part to whole analysis
    - data segmentation
===============================================================================
*/


-- Change over time (year)
SELECT YEAR(order_date) AS order_year,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY YEAR(order_date)

-- Change over time (year, month)
SELECT YEAR(order_date) AS order_year,
	MONTH(order_date) AS order_month,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY MONTH(order_date), YEAR(order_date)
ORDER BY YEAR(order_date), MONTH(order_date)


SELECT DATETRUNC(month, order_date) AS order_date,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
ORDER BY DATETRUNC(month, order_date)

  
-- ------------------------------------------------------------
-- Cumilative Analysis
-- ------------------------------------------------------------
-- total sales for each month and the running total of sales

SELECT order_date,
	total_sales,
	avg_price,
	SUM(total_sales) OVER(ORDER BY order_date) AS running_total,
	AVG(avg_price) OVER(ORDER BY order_date) AS moving_average
FROM (
	SELECT DATETRUNC(month, order_date) AS order_date,
		SUM(sales_amount) AS total_sales,
		AVG(sales_amount) AS avg_price
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(month, order_date)
)t


-- --------------------------------------------------------------------------
-- Performance analysis
-- --------------------------------------------------------------------------
-- yearly performance of products by comparing there sales to both average sales performance 
-- of product and the previous years sales

WITH yearly_product_sales AS (
	SELECT 
		YEAR(f.order_date) order_year,
		p.product_name,
		SUM(f.sales_amount) AS current_sales
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_products p
	ON f.product_key = p.product_key
	WHERE order_date IS NOT NULL
	GROUP BY YEAR(f.order_date), p.product_name
)

SELECT  order_year,
	product_name,
	current_sales, 
	AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales,
	current_sales - AVG(current_sales) OVER(PARTITION BY product_name) AS diff_avg,
	CASE WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Average'
		 WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
		 ELSE 'Average'
	END AS avg_change,
	LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS prev_sales,
	current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_prev,
	CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
		 WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
		 ELSE 'No change'
	END AS avg_change
FROM yearly_product_sales
ORDER BY product_name, order_year


-- --------------------------------------------------------------------------------
-- Part to whole analysis
-- --------------------------------------------------------------------------------
-- category most contributes to overall sales

WITH category_sales AS(
	SELECT p.category,
		SUM(f.sales_amount) AS total_sales
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_products p
	ON f.product_key = p.product_key
	GROUP BY category
)

SELECT category,
	total_sales,
	SUM(total_sales) OVER() AS overall_total,
	CONCAT(ROUND((CAST(total_sales AS FLOAT) / SUM(total_sales) OVER()) * 100, 2), '%') AS percent_of_total
FROM category_sales
ORDER BY total_sales DESC



-- ------------------------------------------------------------------------------------
-- Data Segmentation
-- ------------------------------------------------------------------------------------
-- segment products into cost range and count how many product fall into the range
WITH product_cost_range AS (
	SELECT product_key, product_name,
		cost, 
		CASE WHEN cost < 100THEN 'Below 100'
			WHEN cost BETWEEN 100 AND 500 THEN '100-500'
			WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
			WHEN cost BETWEEN 1000 AND 1500 THEN '1000-1500'
			ELSE 'Above 1500'
		END AS cost_range
	FROM gold.dim_products
)

SELECT cost_range, COUNT(product_key) AS total_count
FROM product_cost_range
GROUP BY cost_range
ORDER BY total_count DESC


-- group customers based on their spending behaviour
-- VIP: atleast 12 month history and 5000+ spending
-- Regular: atleast 12 month history and upto 5000 spending
-- New: less then 12 month.

WITH cust_ord_det AS(
	SELECT 
		c.customer_key, 
		SUM(f.sales_amount) AS amount,
		MIN(f.order_date) AS first_order,
		MAX(f.order_date) AS last_order,
		DATEDIFF(month, MIN(f.order_date), MAX(f.order_date)) AS cust_span
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_customers c 
	ON f.customer_key = c.customer_key
	GROUP BY c.customer_key
)

SELECT cust_status, COUNT(customer_key) AS total FROM (
SELECT customer_key,
	CASE WHEN cust_span > 12 AND amount > 5000 THEN 'VIP'
		 WHEN cust_span >= 12 AND amount <= 5000 THEN 'Regular'
		 ELSE 'New'
	END cust_status
FROM cust_ord_det)t
GROUP BY cust_status





