/*
Category Part-to-Whole Contribution
Calculates total revenue, percentage share of overall sales, order count, and average selling price (ASP) per category.
*/

WITH category_sales AS (
    SELECT
        p.category,
        SUM(f.sales_amount) AS total_revenue,
        COUNT(DISTINCT f.order_number) AS total_orders,
        SUM(f.quantity) AS total_units_sold
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY p.category
)
SELECT
    category,
    total_revenue,
    ROUND(
        CAST(total_revenue AS FLOAT) * 100.0
        / NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS pct_of_total_sales,
    total_orders,
    ROUND(
        CAST(total_revenue AS FLOAT)
        / NULLIF(total_units_sold, 0),
        2
    ) AS avg_selling_price
FROM category_sales
ORDER BY total_revenue DESC;
