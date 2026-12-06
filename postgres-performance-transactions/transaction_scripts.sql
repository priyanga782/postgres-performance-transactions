-- Task 5: Query Index Tuning, Execution Plans & ACID Transactions
-- Database: internship_db

-- 1. Schema & Sequence Setup
ALTER TABLE products
ADD COLUMN IF NOT EXISTS stock_qty INT NOT NULL DEFAULT 1000;

CREATE SEQUENCE IF NOT EXISTS orders_order_id_seq;

SELECT setval(
    'orders_order_id_seq',
    COALESCE((SELECT MAX(order_id) FROM orders), 0) + 1,
    false
);

ALTER TABLE orders
ALTER COLUMN order_id SET DEFAULT nextval('orders_order_id_seq');

ALTER SEQUENCE orders_order_id_seq OWNED BY orders.order_id;

-- 2. Seed 60,000 Orders
INSERT INTO orders (customer_id, product_id, quantity, order_date, order_status)
SELECT
    (1 + (g % 6))::INT AS customer_id,
    (1 + ((g * 3) % 6))::INT AS product_id,
    (1 + (g % 5))::INT AS quantity,
    (DATE '2024-01-01' + (g % 700))::DATE AS order_date,
    CASE
        WHEN g % 10 = 0 THEN 'Cancelled'
        WHEN g % 7 = 0 THEN 'Pending'
        ELSE 'Completed'
    END AS order_status
FROM generate_series(1, 60000) AS g;

-- 3. Execution Plans (Run BEFORE & AFTER creating indexes)
EXPLAIN ANALYZE
SELECT order_id, product_id, quantity, order_date
FROM orders
WHERE customer_id = 2
  AND order_date >= DATE '2025-01-01';

EXPLAIN ANALYZE
SELECT order_id, customer_id, quantity, order_date
FROM orders
WHERE order_status = 'Completed'
  AND order_date >= DATE '2025-06-01';

-- 4. Indexes
CREATE INDEX IF NOT EXISTS idx_orders_customer_id
ON orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer_date
ON orders (customer_id, order_date);

CREATE INDEX IF NOT EXISTS idx_orders_completed_recent
ON orders (order_date)
WHERE order_status = 'Completed';

-- 5. ACID Transaction: Commit Example (Order + Stock Deduction)
BEGIN;

SELECT product_id, product_name, stock_qty
FROM products
WHERE product_id = 1
FOR UPDATE;

INSERT INTO orders (customer_id, product_id, quantity, order_date, order_status)
VALUES (2, 1, 3, CURRENT_DATE, 'Completed');

UPDATE products
SET stock_qty = stock_qty - 3
WHERE product_id = 1;

COMMIT;

-- 6. ACID Transaction: Rollback Example (Reverting Uncommitted Stock Change)
BEGIN;

UPDATE products
SET stock_qty = stock_qty - 50
WHERE product_id = 1;

SELECT product_id, stock_qty
FROM products
WHERE product_id = 1;

ROLLBACK;

SELECT product_id, stock_qty
FROM products
WHERE product_id = 1;