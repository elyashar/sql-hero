#!/bin/sh
set -eu
psql -X -w -v ON_ERROR_STOP=1 -U postgres -d postgres \
  -c 'CREATE USER analyst' \
  -c 'CREATE DATABASE superstore OWNER analyst'
psql -X -w -v ON_ERROR_STOP=1 -U analyst -d superstore <<'SQL'
CREATE TABLE public.customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT CONSTRAINT customers_segment_check
        CHECK (segment IN ('Consumer', 'Corporate', 'Home Office'))
);

INSERT INTO public.customers (customer_id, name, segment) VALUES
    ('DP-13000', 'Darren Powers', 'Consumer'),
    ('PO-19195', 'Phillina Ober', 'Home Office'),
    ('MB-18085', 'Mick Brown', 'Consumer'),
    ('ME-17320', 'Maria Etezadi', 'Home Office'),
    ('JO-15145', 'Jack O''Briant', 'Corporate'),
    ('LS-17230', 'Lycoris Saunders', 'Consumer'),
    ('VS-21820', 'Vivek Sundaresam', 'Consumer'),
    ('MS-17830', 'Melanie Seite', 'Consumer'),
    ('AJ-10780', 'Anthony Jacobs', 'Corporate'),
    ('SV-20365', 'Seth Vernon', 'Consumer'),
    ('BD-11605', 'Brian Dahlen', 'Consumer'),
    ('ND-18370', 'Natalie DeCherney', 'Consumer'),
    ('MM-17920', 'Michael Moore', 'Consumer');

CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL REFERENCES customers (customer_id),
    order_date DATE NOT NULL,
    ship_date DATE,
    CHECK (ship_date >= order_date)
);
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
VALUES
    ('US-2023-112326', 'PO-19195', '2023-01-04', '2023-01-08');

INSERT INTO orders (order_id, customer_id, order_date, ship_date)
VALUES
    ('US-2024-110891', 'PO-19195', '2024-11-20', '2024-11-24'),
    ('US-2024-165512', 'VS-21820', '2024-05-24', '2024-05-26');

CREATE TABLE products (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_code TEXT NOT NULL,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    sub_category TEXT NOT NULL,
    UNIQUE (product_code, name)
);
INSERT INTO products (product_code, name, category, sub_category)
VALUES
    ('OFF-BI-10004094', 'GBC Standard Plastic Binding Systems Combs', 'Office Supplies', 'Binders'),
    ('OFF-LA-10003223', 'Avery 508', 'Office Supplies', 'Labels'),
    ('OFF-ST-10002743', 'SAFCO Boltless Steel Shelving', 'Office Supplies', 'Storage'),
    ('FUR-CH-10002880', 'Global High-Back Leather Tilter, Burgundy', 'Furniture', 'Chairs'),
    ('OFF-BI-10001249', 'Avery Heavy-Duty EZD View Binder with Locking Rings', 'Office Supplies', 'Binders');

CREATE TABLE order_items (
    row_id INTEGER PRIMARY KEY,
    order_id TEXT NOT NULL REFERENCES orders (order_id),
    product_id INTEGER NOT NULL REFERENCES products (product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    sales NUMERIC NOT NULL CHECK (sales >= 0),
    discount NUMERIC NOT NULL CHECK (discount BETWEEN 0 AND 1),
    profit NUMERIC NOT NULL
);
INSERT INTO order_items (row_id, order_id, product_id, quantity, sales, discount, profit)
VALUES
    (2, 'US-2023-112326', 1, 2, 3.54, 0.8, -5.487),
    (3, 'US-2023-112326', 2, 3, 11.784, 0.2, 4.2717),
    (4, 'US-2023-112326', 3, 3, 272.736, 0.2, -64.7748);
INSERT INTO order_items (row_id, order_id, product_id, quantity, sales, discount, profit)
VALUES
    (3719, 'US-2024-110891', 4, 4, 344.372, 0.3, -93.4724),
    (2575, 'US-2024-165512', 4, 7, 602.651, 0.3, -163.5767),
    (2576, 'US-2024-165512', 5, 6, 7.656, 0.8, -13.0152);

CREATE TABLE returns (
    order_id TEXT PRIMARY KEY REFERENCES orders (order_id)
);

BEGIN;
INSERT INTO orders (order_id, customer_id, order_date, ship_date)
VALUES
    ('US-2023-108609', 'AJ-10780', '2023-10-31', '2023-11-02');
INSERT INTO products (product_code, name, category, sub_category)
VALUES
    ('FUR-TA-10003954', 'Hon 94000 Series Round Tables', 'Furniture', 'Tables')
RETURNING product_id, product_code;
INSERT INTO order_items (row_id, order_id, product_id, quantity, sales, discount, profit)
VALUES
    (1421, 'US-2023-108609', 6, 8, 1421.664, 0.4, -734.5264);
INSERT INTO returns (order_id) VALUES ('US-2023-108609');
COMMIT;

CREATE SCHEMA staging;
CREATE TABLE staging.people (
    regional_manager TEXT NOT NULL,
    region TEXT PRIMARY KEY
);
\copy staging.people FROM 'people.csv' WITH (FORMAT csv, HEADER MATCH)
CREATE TABLE staging.orders (
    row_id INTEGER PRIMARY KEY,
    order_id TEXT NOT NULL,
    order_date DATE,
    ship_date DATE,
    ship_mode TEXT,
    customer_id TEXT NOT NULL,
    customer_name TEXT,
    segment TEXT,
    country TEXT,
    city TEXT,
    state_province TEXT,
    postal_code TEXT,
    region TEXT,
    product_code TEXT,
    category TEXT,
    sub_category TEXT,
    product_name TEXT,
    sales NUMERIC,
    quantity INTEGER,
    discount NUMERIC,
    profit NUMERIC
);
\copy staging.orders FROM 'orders.csv' WITH (FORMAT csv, HEADER MATCH)
CREATE TABLE staging.returns (
    order_id TEXT PRIMARY KEY,
    returned TEXT NOT NULL
);
\copy staging.returns FROM 'returns.csv' WITH (FORMAT csv, HEADER MATCH)

UPDATE staging.orders
SET postal_code = '0' || postal_code
WHERE country = 'United States'
  AND LENGTH(postal_code) = 4;

CREATE TABLE staging.orders_to_review AS
SELECT order_id
FROM staging.orders
GROUP BY order_id
HAVING COUNT(DISTINCT customer_id) > 1;

INSERT INTO customers (customer_id, name, segment)
SELECT DISTINCT customer_id, customer_name, segment
FROM staging.orders
ON CONFLICT (customer_id) DO NOTHING;
INSERT INTO products (product_code, name, category, sub_category)
SELECT DISTINCT product_code, product_name, category, sub_category
FROM staging.orders
ON CONFLICT (product_code, name) DO NOTHING;

INSERT INTO orders (order_id, customer_id, order_date, ship_date)
SELECT DISTINCT order_id, customer_id, order_date, ship_date
FROM staging.orders
WHERE order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
)
ON CONFLICT (order_id) DO NOTHING;

INSERT INTO order_items
    (row_id, order_id, product_id, quantity, sales, discount, profit)
SELECT s.row_id, s.order_id, p.product_id,
       s.quantity, s.sales, s.discount, s.profit
FROM staging.orders AS s
JOIN products AS p ON s.product_code = p.product_code
                  AND s.product_name = p.name
WHERE s.order_id NOT IN (
    SELECT order_id FROM staging.orders_to_review
)
ON CONFLICT (row_id) DO NOTHING;

INSERT INTO returns (order_id)
SELECT order_id
FROM staging.returns
WHERE returned = 'Yes'
ON CONFLICT (order_id) DO NOTHING;
SQL
