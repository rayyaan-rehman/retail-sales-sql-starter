-- Run with: sqlite3 retail.db < retail_sales.sql
-- This script rebuilds its demo tables and views. Use a dedicated demo database.
PRAGMA foreign_keys = ON;

BEGIN;
DROP VIEW IF EXISTS monthly_sales;
DROP VIEW IF EXISTS product_performance;
DROP VIEW IF EXISTS order_totals;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    ordered_on TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('completed', 'cancelled'))
);

CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents >= 0),
    PRIMARY KEY (order_id, product_id)
);

-- Prices belong to order lines so each sale keeps its original price.
INSERT INTO products VALUES
    (1, 'Notebook', 'Stationery'),
    (2, 'Pen set', 'Stationery'),
    (3, 'Desk lamp', 'Office'),
    (4, 'Monitor stand', 'Office'),
    (5, 'Cable clips', 'Office');

INSERT INTO orders VALUES
    (101, '2026-01-05', 'completed'),
    (102, '2026-01-22', 'completed'),
    (103, '2026-01-27', 'cancelled'),
    (104, '2026-02-04', 'completed'),
    (105, '2026-02-18', 'completed'),
    (106, '2026-02-23', 'completed'),
    (107, '2026-03-10', 'completed'),
    (108, '2026-03-19', 'completed');

INSERT INTO order_items VALUES
    (101, 1, 2, 500), (101, 2, 1, 800),
    (102, 3, 1, 2400),
    (103, 4, 2, 3500),
    (104, 2, 3, 800),
    (105, 1, 1, 450), (105, 4, 1, 3500),
    (106, 3, 2, 2200),
    (107, 1, 4, 500), (107, 2, 2, 750),
    (108, 4, 1, 3500);

CREATE VIEW order_totals AS
SELECT
    orders.order_id,
    orders.ordered_on,
    SUM(order_items.quantity) AS units,
    SUM(order_items.quantity * order_items.unit_price_cents) AS revenue_cents
FROM orders
JOIN order_items USING (order_id)
WHERE orders.status = 'completed'
GROUP BY orders.order_id, orders.ordered_on;

CREATE VIEW monthly_sales AS
SELECT
    strftime('%Y-%m', ordered_on) AS month,
    COUNT(*) AS completed_orders,
    SUM(units) AS units,
    SUM(revenue_cents) AS revenue_cents,
    ROUND(AVG(revenue_cents) / 100.0, 2) AS average_order_value_usd
FROM order_totals
GROUP BY strftime('%Y-%m', ordered_on);

CREATE VIEW product_performance AS
SELECT
    products.product_id,
    products.product_name,
    products.category,
    COALESCE(SUM(completed_items.quantity), 0) AS units,
    COALESCE(SUM(completed_items.quantity * completed_items.unit_price_cents), 0)
        AS revenue_cents
FROM products
LEFT JOIN (
    SELECT order_items.*
    FROM order_items
    JOIN orders USING (order_id)
    WHERE orders.status = 'completed'
) AS completed_items USING (product_id)
GROUP BY products.product_id, products.product_name, products.category;
COMMIT;
