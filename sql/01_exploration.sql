-- Step 2: first look at the data

-- 1. Dupixent sales by year, most recent first
SELECT year, sales_meur
FROM product_sales
WHERE product = 'Dupixent'
ORDER BY year DESC;

-- 2. Top 5 products by sales in 2025
SELECT product, sales_meur
FROM product_sales
WHERE year = 2025
ORDER BY sales_meur DESC
LIMIT 5;

-- 3. Total sales of the tracked products, by year
SELECT year, SUM(sales_meur) AS tracked_sales_meur
FROM product_sales
GROUP BY year
ORDER BY year;

-- 4. Products that sold more than 2 billion euros at least one year
SELECT product, MAX(sales_meur) AS best_year_sales_meur
FROM product_sales
GROUP BY product
HAVING MAX(sales_meur) > 2000
ORDER BY best_year_sales_meur DESC;

-- 5. Number of years of data per product (fewer than 6 = launched after 2020)
SELECT product, COUNT(*) AS n_years, MIN(year) AS first_year
FROM product_sales
GROUP BY product
ORDER BY n_years, product;

