-- Step 7: 2026-2027 sales scenarios
-- Growth used = last yearly growth, capped at +30%

WITH last_two AS (
    SELECT
        product,
        MAX(sales_meur) FILTER (WHERE year = 2025) AS sales_2025,
        MAX(sales_meur) FILTER (WHERE year = 2024) AS sales_2024
    FROM product_sales
    GROUP BY product
),
base AS (
    SELECT
        product,
        sales_2025,
        LEAST(sales_2025 / sales_2024 - 1, 0.30) AS growth
    FROM last_two
),
scenarios (scenario, shift) AS (
    VALUES ('Low', -0.05), ('Central', 0.00), ('High', 0.05)
),
projection AS (
    SELECT
        b.product,
        sc.scenario,
        y.year,
        b.sales_2025 * POWER(1 + b.growth + sc.shift, y.year - 2025) AS sales_meur
    FROM base AS b
    CROSS JOIN scenarios AS sc
    CROSS JOIN generate_series(2026, 2027) AS y(year)
)
SELECT
    scenario,
    year,
    ROUND(SUM(sales_meur)) AS portfolio_sales_meur
FROM projection
GROUP BY scenario, year
ORDER BY year, portfolio_sales_meur;