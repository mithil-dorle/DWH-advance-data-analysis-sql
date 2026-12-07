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


CREATE OR ALTER VIEW gold.report_products AS
WITH base_query AS (
    /* 1. Base Query: Retrieve core transaction and product columns */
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
    WHERE f.order_date IS NOT NULL
),
product_aggregations AS (
    /* 2. Product Aggregations: Summarize key metrics at the product level */
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan_months,
        MAX(order_date) AS last_sale_date,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        ROUND(
            AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)),
            2
        ) AS avg_selling_price
    FROM base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)
/* 3. Final Query: Combine product metrics with KPIs and tier segmentation */
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    last_sale_date,
    -- Note: Replace GETDATE() with (SELECT MAX(order_date) FROM gold.fact_sales) if analyzing static historical data
    DATEDIFF(month, last_sale_date, GETDATE()) AS recency_months,
    CASE
        WHEN total_sales > 50000 THEN 'High-Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_segment,
    lifespan_months,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,
    -- Average Order Revenue (AOR)
    ROUND(
        CAST(total_sales AS FLOAT) / NULLIF(total_orders, 0),
        2
    ) AS avg_order_revenue,
    -- Average Monthly Revenue
    ROUND(
        CASE
            WHEN lifespan_months = 0 THEN CAST(total_sales AS FLOAT)
            ELSE CAST(total_sales AS FLOAT) / lifespan_months
        END,
        2
    ) AS avg_monthly_revenue
FROM product_aggregations;
