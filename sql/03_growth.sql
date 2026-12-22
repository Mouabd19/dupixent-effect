-- Step 4: year-over-year growth and growth since launch


-- 1. Year-over-year growth of each product
WITH yearly AS (
    SELECT
        product,
        year,
        sales_meur,
        LAG(sales_meur) OVER (PARTITION BY product ORDER BY year) AS prev_sales_meur
    FROM product_sales
)
SELECT
    product,
    year,
    sales_meur,
    ROUND(100 * (sales_meur / prev_sales_meur - 1), 1) AS yoy_growth_pct
FROM yearly
WHERE prev_sales_meur IS NOT NULL
ORDER BY product, year;


-- 2. Compound annual growth rate (CAGR) from the first year to 2025
WITH ranked AS (
    SELECT
        product,
        year,
        sales_meur,
        ROW_NUMBER() OVER (PARTITION BY product ORDER BY year)      AS rn_first,
        ROW_NUMBER() OVER (PARTITION BY product ORDER BY year DESC) AS rn_last
    FROM product_sales
),
first_last AS (
    SELECT
        product,
        MAX(year)       FILTER (WHERE rn_first = 1) AS first_year,
        MAX(sales_meur) FILTER (WHERE rn_first = 1) AS first_sales_meur,
        MAX(sales_meur) FILTER (WHERE rn_last = 1)  AS sales_2025_meur
    FROM ranked
    GROUP BY product
)
SELECT
    product,
    first_year,
    first_sales_meur,
    sales_2025_meur,
    ROUND(100 * (POWER(sales_2025_meur / first_sales_meur, 1.0 / (2025 - first_year)) - 1), 1) AS cagr_pct
FROM first_last
ORDER BY cagr_pct DESC;
