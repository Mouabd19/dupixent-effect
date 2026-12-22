-- Step 8: backtest. Forecast 2023, 2024 and 2025 using only earlier years

WITH origins AS (
    SELECT generate_series(2022, 2024) AS origin_year
),
history AS (
    SELECT
        o.origin_year,
        s.product,
        MAX(s.sales_meur) FILTER (WHERE s.year = o.origin_year)     AS last_sales,
        MAX(s.sales_meur) FILTER (WHERE s.year = o.origin_year - 1) AS prev_sales,
        (EXP(REGR_SLOPE(LN(s.sales_meur), s.year)
            FILTER (WHERE s.year >= o.origin_year - 2)) - 1)::NUMERIC AS trend_growth
    FROM origins AS o
    JOIN product_sales AS s ON s.year <= o.origin_year
    GROUP BY o.origin_year, s.product
    HAVING COUNT(*) >= 3
),
forecasts AS (
    SELECT
        h.product,
        a.sales_meur AS actual,
        h.last_sales AS naive,
        h.last_sales * (1 + h.trend_growth) AS trend,
        h.last_sales * (1 + LEAST(h.last_sales / h.prev_sales - 1, 0.30)) AS capped
    FROM history AS h
    JOIN product_sales AS a
        ON a.product = h.product AND a.year = h.origin_year + 1
)
SELECT
    COUNT(*) AS n_forecasts,
    ROUND(100 * AVG(ABS(naive  / actual - 1)), 1) AS naive_error_pct,
    ROUND(100 * AVG(ABS(trend  / actual - 1)), 1) AS trend_error_pct,
    ROUND(100 * AVG(ABS(capped / actual - 1)), 1) AS capped_error_pct
FROM forecasts;