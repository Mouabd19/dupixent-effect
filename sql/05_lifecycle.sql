-- Step 6: life-cycle stage of each product, and change since peak

WITH trend AS (
    SELECT
        product,
        MIN(year) AS first_year,
        EXP(REGR_SLOPE(LN(sales_meur), year) FILTER (WHERE year >= 2023)) - 1 AS recent_growth
    FROM product_sales
    GROUP BY product
),
ranked AS (
    SELECT
        product,
        year,
        sales_meur,
        ROW_NUMBER() OVER (PARTITION BY product ORDER BY sales_meur DESC) AS rn
    FROM product_sales
),
peak AS (
    SELECT product, year AS peak_year, sales_meur AS peak_sales_meur
    FROM ranked
    WHERE rn = 1
)
SELECT
    t.product,
    ROUND(100 * t.recent_growth::NUMERIC, 1) AS recent_growth_pct,
    CASE
        WHEN t.first_year >= 2021     THEN 'Launch'
        WHEN t.recent_growth >= 0.05  THEN 'Growth'
        WHEN t.recent_growth >= -0.05 THEN 'Mature'
        ELSE 'Decline'
    END AS stage,
    p.peak_year,
    p.peak_sales_meur,
    s.sales_meur AS sales_2025_meur,
    ROUND(100 * (s.sales_meur / p.peak_sales_meur - 1), 1) AS change_since_peak_pct
FROM trend AS t
JOIN peak AS p ON p.product = t.product
JOIN product_sales AS s ON s.product = t.product AND s.year = 2025
ORDER BY stage, recent_growth_pct DESC;