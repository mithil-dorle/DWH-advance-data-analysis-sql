/*Top & Bottom Product Rankings (04_magnitude_ranking.sql)
Ranks every active product by revenue to pinpoint top-performing SKUs and underperformers.
*/

WITH product_ranking AS (
    SELECT
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        SUM(f.sales_amount) AS total_revenue,
        SUM(f.quantity) AS total_units_sold,
        RANK() OVER (ORDER BY SUM(f.sales_amount) DESC) AS top_rank,
        RANK() OVER (ORDER BY SUM(f.sales_amount) ASC) AS bottom_rank
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory
)
SELECT
    top_rank,
    product_name,
    category,
    subcategory,
    total_revenue,
    total_units_sold
FROM product_ranking
WHERE top_rank <= 10 OR bottom_rank <= 10
ORDER BY top_rank;
