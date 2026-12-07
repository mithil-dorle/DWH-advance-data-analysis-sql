/*
=========================================================================================
                                   CUSTOMER REPORT
=========================================================================================
Purpose:
		- This report consolidates key customer metrics and behaviours

Highlights:
		1. Gather essential fields such as names, ages, and transaction details.
		2. Segment customers into categories (VIP, Regular, New) and age groups.
		3. Aggregate customer level martices:
			- total orders
			- total sales
			- total quantity purchased
			- total products
			- lifespan(in months)
		4. Calculate Valuable KPIs:
			- recency (months since last order)
			- average order values
			- average monthly spend

This query will produce view in your database which can be accessed by:
`SELECT * FROM gold.report_customers`
=========================================================================================
*/

IF OBJECT_ID('gold.report_customers', 'V') IS NOT NULL
    DROP VIEW gold.report_customers;
GO

CREATE VIEW gold.report_customers AS
-- Base query with basic transformations.
	WITH base_query AS (
		SELECT
			f.order_number,
			f.product_key,
			f.order_date,
			f.sales_amount,
			f.quantity,
			c.customer_key,
			c.customer_number,
			CONCAT(c.first_name,' ',c.last_name) AS full_name,
			DATEDIFF(year, c.birthdate, GETDATE()) AS age
		FROM gold.fact_sales f
		LEFT JOIN gold.dim_customers c
		ON f.customer_key = c.customer_key
		WHERE order_date IS NOT NULL
	),


-- aggregation query
	customer_aggregation AS (
	SELECT
		customer_key,
		customer_number,
		full_name,
		age,
		COUNT(DISTINCT order_number) AS total_orders,
		SUM(sales_amount) AS total_sales,
		SUM(quantity) AS total_quantity,
		COUNT(DISTINCT product_key) AS total_product,
		MAX(order_date) AS last_order,
		DATEDIFF(month, MIN(order_date), MAX(order_date)) AS life_span
	FROM base_query
	GROUP BY customer_key,
			 customer_number,
			 full_name,
			 age
	)



	SELECT
		customer_key,
		customer_number,
		full_name,
		age,
		CASE WHEN age < 20 THEN 'Under 20'
			 WHEN age BETWEEN 20 AND 40 THEN '20-40'
			 WHEN age BETWEEN 41 AND 60 THEN '41-60'
			 WHEN age BETWEEN 61 AND 80 THEN '61-80'
			 WHEN age BETWEEN 81 AND 100 THEN '81-100'
			 ELSE 'Above 100'
		END age_segment,
		CASE WHEN life_span > 12 AND total_sales > 5000 THEN 'VIP'
			 WHEN life_span >= 12 AND total_sales <= 5000 THEN 'Regular'
			 ELSE 'New'
		END cust_segment,
		DATEDIFF(month, last_order, GETDATE()) AS recency,
		last_order,
		total_orders,
		total_sales,
		total_quantity,
		total_product,
		life_span,
		-- average order value
		CASE WHEN total_orders = 0 THEN 0
			ELSE total_sales / total_orders
		END avg_order_val,
		-- average monthly sales
		CASE WHEN life_span = 0 THEN total_sales
			 ELSE total_sales / life_span
		END avg_monthly_sales
	FROM customer_aggregation


