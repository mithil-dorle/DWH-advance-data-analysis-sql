/*
===========================================================================================
                                     PRODUCT REPORT
===========================================================================================
Purpose:
		- This report consolidate key product metrics and behaviors.

Highlight:
		1. Gather essential fields such as productname, category, subcategory and cost.
		2. Segment products by revenue to identify High, Medium and Low sales.
		3. Aggregation Product level metrics:
			- total orders
			- total sales
			- total quantity sold
			- total customers (unique)
			- lifespan in months
		4. Calculate valuable KPIs:
			- recency (month since last sale)
			- average order revenue
			- average monthly revenue

=============================================================================================
*/


IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
    DROP VIEW gold.report_products;
GO

CREATE VIEW gold.report_products AS
  -- Base query
	WITH base_query AS (
		SELECT 
			f.order_number,
			f.order_date,
			f.customer_key,
			f.sales_amount,
			f.quantity,
			p.product_key,
			p.product_name,
			p.category,
			p.subcategory,
			p.cost
		FROM gold.fact_sales f
		LEFT JOIN gold.dim_products p
		ON f.product_key = p.product_key
		WHERE order_date IS NOT NULL
	),

	product_aggregation AS(
  -- aggregation query 
		SELECT 
			product_key,
			product_name,
			category,
			subcategory,
			cost,
			DATEDIFF(month, MIN(order_date), MAX(order_date)) AS life_span,
			COUNT(DISTINCT order_date) AS total_order,
			MAX(order_date) AS last_sales_date,
			SUM(sales_amount) AS total_sales,
			SUM(quantity)  AS total_quantity,
			COUNT(DISTINCT customer_key) AS total_customer,
			ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity,0)),2) AS avg_selling_price
		FROM base_query
		GROUP BY
			product_key,
			product_name,
			category,
			subcategory,
			cost
	)

	SELECT 
		product_key,
		product_name,
		category,
		subcategory,
		cost,
		last_sales_date,
		DATEDIFF(month, last_sales_date, GETDATE()) AS recency,
		CASE WHEN total_sales > 50000 THEN 'High Sale'
			 WHEN total_sales >= 10000 THEN 'Medium Sales'
			 ELSE 'Low Sales'
		END sales_performance,
		life_span,
		total_order,
		total_sales,
		total_quantity,
		total_customer,
		avg_selling_price,
		-- Average Order Revenue (AOR)
		CASE
			WHEN total_order = 0 THEN 0
			ELSE total_sales / total_order
		END AS avg_order_revenue,

		-- Average Monthly Revenue
		CASE
			WHEN life_span = 0 THEN total_sales
			ELSE total_sales / life_span
		END AS avg_monthly_revenue
	FROM product_aggregation

