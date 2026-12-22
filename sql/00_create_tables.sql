-- Create the 4 Sanofi tables and load the CSV files -- 

DROP TABLE IF EXISTS product_sales, products, regional_sales, annual_results;

CREATE TABLE annual_results (
    year                     INTEGER PRIMARY KEY,
    net_sales_meur           NUMERIC NOT NULL,
    consumer_health_meur     NUMERIC,   -- empty from 2024 (Opella carved out)
    rd_expenses_meur         NUMERIC,
    business_net_income_meur NUMERIC,
    business_eps_eur         NUMERIC,
    scope                    TEXT    
);

CREATE TABLE regional_sales (
    year       INTEGER,
    region     TEXT,
    sales_meur NUMERIC NOT NULL,
    PRIMARY KEY (year, region)
);

CREATE TABLE products (
    product          TEXT PRIMARY KEY,
    therapeutic_area TEXT,
    business_unit    TEXT
);

CREATE TABLE product_sales (
    year       INTEGER,
    product    TEXT,
    sales_meur NUMERIC NOT NULL,
    PRIMARY KEY (year, product)
);

\copy annual_results  FROM 'data/sanofi_annuel.csv'          WITH (FORMAT csv, HEADER true)
\copy regional_sales  FROM 'data/sanofi_regions.csv'         WITH (FORMAT csv, HEADER true)
\copy products        FROM 'data/sanofi_produits.csv'        WITH (FORMAT csv, HEADER true)
\copy product_sales   FROM 'data/sanofi_ventes_produits.csv' WITH (FORMAT csv, HEADER true)

-- a Check: number of rows per table --

SELECT 'annual_results' AS table_name, COUNT(*) AS n_rows FROM annual_results
UNION ALL SELECT 'regional_sales',     COUNT(*) FROM regional_sales
UNION ALL SELECT 'products',           COUNT(*) FROM products
UNION ALL SELECT 'product_sales',      COUNT(*) FROM product_sales;
