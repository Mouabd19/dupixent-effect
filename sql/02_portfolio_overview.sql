-- Step 3: joins. Portfolio by business unit, and weight of the tracked products in the group

-- 1. Sales by business unit in 2025
-- Kevzara is not in the products table: LEFT JOIN keeps it, COALESCE labels it
SELECT 
    COALESCE(p.business_unit, 'Unclassified') AS business_unit,
    COUNT(*)                                  AS n_products,
    SUM(s.sales_meur)                         AS sales_meur
FROM product_sales AS s
LEFT JOIN products AS p ON p.product = s.product
WHERE s.year = 2025
GROUP BY COALESCE(p.business_unit, 'Unclassified')
ORDER BY sales_meur DESC;

-- 2. Share of the tracked products in like-for-like group sales
--    Like-for-like = without Consumer Health (Opella), which left the group in 2024
SELECT
    a.year,
    a.net_sales_meur - COALESCE(a.consumer_health_meur, 0) AS lfl_sales_meur,
    SUM(s.sales_meur)                                     AS tracked_sales_meur,
    ROUND(100 * SUM(s.sales_meur)
          / (a.net_sales_meur - COALESCE(a.consumer_health_meur, 0)), 1) AS tracked_share_pct
FROM annual_results AS a
JOIN product_sales AS s ON s.year = a.year
GROUP BY a.year, a.net_sales_meur, a.consumer_health_meur
ORDER BY a.year;