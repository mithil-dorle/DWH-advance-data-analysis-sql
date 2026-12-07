/*Dimensions Exploration 
Identifies unique categorical attributes and hierarchies across your dimension tables to understand data granularity.   
*/


-- A. Explore all countries where customers reside
SELECT DISTINCT
    country
FROM gold.dim_customers
ORDER BY country;

-- B. Explore the product hierarchy (Category -> Subcategory -> Product)
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM gold.dim_products
ORDER BY category, subcategory, product_name;
