# PostgreSQL Query Index Tuning, Execution Plans & ACID Transactions Report

## 1. Environment & Dataset Setup
- **Database:** `internship_db`
- **Tables:** `customers`, `products` (added `stock_qty` column), `orders` (`order_id` sequence configured)
- **Workload Size:** 60,000 synthetic rows inserted into `orders` via `generate_series`

## 2. Indexing Strategy
- `idx_orders_customer_id`: B-tree index on `orders(customer_id)` for customer-level lookups.
- `idx_orders_customer_date`: Composite B-tree index on `orders(customer_id, order_date)` for filtering by customer and date range together.
- `idx_orders_completed_recent`: Partial index on `orders(order_date)` where `order_status = 'Completed'` to keep recent completed-order queries compact and fast.

## 3. Execution Plan Comparison (`EXPLAIN ANALYZE`)
| Query | Before Index (Scan & Time) | After Index (Scan & Time) | Key Takeaway |
| :--- | :--- | :--- | :--- |
| Customer + Date filter (`customer_id = 2`, `order_date >= '2025-01-01'`) | `Seq Scan` (`<time> ms`) | `Index Scan` / `Bitmap Index Scan` (`<time> ms`) | Avoids scanning all 60,000 rows |
| Completed orders + Date filter (`order_status = 'Completed'`, `order_date >= '2025-06-01'`) | `Seq Scan` (`<time> ms`) | `Index Scan` / `Bitmap Index Scan` (`<time> ms`) | Partial index targets only `'Completed'` rows |

## 4. ACID Transaction Verification
- **Atomicity & Durability (`COMMIT`):** Inserted a new order for `product_id = 1` and decremented `stock_qty` inside a single `BEGIN ... COMMIT` block so both changes persist together.
- **Isolation / Concurrency (`FOR UPDATE`):** Locked the target `products` row during the transaction to prevent concurrent stock race conditions.
- **Rollback Safety (`ROLLBACK`):** Tested a stock reduction inside `BEGIN ... ROLLBACK`, confirming `stock_qty` returned to its prior state when rolled back.