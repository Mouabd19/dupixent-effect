-- Step 5: a log-linear trend model for each product


-- ln(sales) = a + b * year  =>  sales grow by (e^b - 1) per year

SELECT
    product,
    COUNT(*) AS n_years,
    ROUND((EXP(REGR_SLOPE(LN(sales_meur), year)) - 1)::NUMERIC, 3) AS trend_growth_all,
    ROUND((EXP(REGR_SLOPE(LN(sales_meur), year) FILTER (WHERE year >= 2023)) - 1)::NUMERIC, 3) AS trend_growth_recent,
    ROUND((REGR_R2(LN(sales_meur), year) FILTER (WHERE year >= 2023))::NUMERIC, 2) AS r2_recent
FROM product_sales
GROUP BY product
ORDER BY trend_growth_recent DESC;