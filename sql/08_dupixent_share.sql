-- Step 9: which products drive the 2027 forecast? (central scenario)

WITH last_two AS (
    SELECT
        product,
        MAX(sales_meur) FILTER (WHERE year = 2025) AS sales_2025,
        MAX(sales_meur) FILTER (WHERE year = 2024) AS sales_2024
    FROM product_sales
    GROUP BY product
),
forecast AS (
    SELECT
        product,
        sales_2025,
        sales_2025 * POWER(1 + LEAST(sales_2025 / sales_2024 - 1, 0.30), 2) AS sales_2027
    FROM last_two
)
SELECT
    product,
    sales_2025,
    ROUND(sales_2027) AS sales_2027,
    ROUND(100 * sales_2027 / SUM(sales_2027) OVER (), 1) AS share_2027_pct,
    ROUND(100 * (sales_2027 - sales_2025) / SUM(sales_2027 - sales_2025) OVER (), 1) AS share_of_increase_pct
FROM forecast
ORDER BY sales_2027 DESC;