/*Data Segmentation 
Groups products into cost brackets and categorizes customers into VIP, Regular, and New tiers
*/

-- A. Segment products into cost ranges and count products in each bracket
WITH product_segments AS (
    SELECT
        product_key,
        product_name,
        cost,
        CASE
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100 - 500'
            WHEN cost BETWEEN 501 AND 1000 THEN '501 - 1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM gold.dim_products
)
SELECT
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;

-- B. Segment customers into VIP, Regular, and New tiers based on lifespan & spend
WITH customer_spending AS (
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spending,
        MIN(f.order_date) AS first_order,
        MAX(f.order_date) AS last_order,
        DATEDIFF(month, MIN(f.order_date), MAX(f.order_date)) AS lifespan_months
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_customers c
        ON f.customer_key = c.customer_key
    WHERE f.order_date IS NOT NULL
    GROUP BY c.customer_key
),
segmented_customers AS (
    SELECT
        customer_key,
        total_spending,
        lifespan_months,
        CASE
            WHEN lifespan_months >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN lifespan_months >= 12 AND total_spending <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment
    FROM customer_spending
)
SELECT
    customer_segment,
    COUNT(customer_key) AS customer_count,
    ROUND(COUNT(customer_key) * 100.0 / SUM(COUNT(customer_key)) OVER (), 2) AS pct_of_customers,
    SUM(total_spending) AS total_revenue,
    ROUND(SUM(total_spending) * 100.0 / SUM(SUM(total_spending)) OVER (), 2) AS pct_of_revenue
FROM segmented_customers
GROUP BY customer_segment
ORDER BY total_revenue DESC;
