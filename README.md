# PostgreSQL Query Index Tuning, Execution Plans & ACID Transactions

A hands-on database performance tuning and transaction management project built on PostgreSQL (`internship_db`). This repository demonstrates how indexing strategies eliminate full table scans on a **60,000-row** dataset and how **ACID transactions** preserve inventory integrity during concurrent operations.

---

## Project Files

| File | Description |
| :--- | :--- |
| [`transaction_scripts.sql`](./transaction_scripts.sql) | Complete SQL workflow: schema/sequence setup, 60,000-row synthetic data generation, before/after `EXPLAIN ANALYZE` queries, index creation, and `COMMIT`/`ROLLBACK` transaction blocks. |
| [`optimization_report.md`](./optimization_report.md) | Structured performance report comparing execution plans (`Seq Scan` vs. `Index Scan`) and documenting ACID transaction verification. |

---

## Key Highlights

### 1. Large-Scale Dataset Simulation
- Configured `stock_qty` tracking on `products` and an auto-incrementing sequence (`orders_order_id_seq`) on `orders`.
- Generated **60,000 synthetic order records** using PostgreSQL's `generate_series` across `customers`, `products`, and `orders` with realistic status distributions (`Completed`, `Pending`, `Cancelled`).

### 2. Query Optimization & Indexing Strategy
Evaluated query execution plans using `EXPLAIN ANALYZE` before and after creating targeted indexes:
- **Single-Column B-Tree Index (`idx_orders_customer_id`):** Optimizes customer-level order lookups.
- **Composite Index (`idx_orders_customer_date`):** Accelerates multi-condition filtering on `(customer_id, order_date)`.
- **Partial Index (`idx_orders_completed_recent`):** Indexes `order_date` exclusively where `order_status = 'Completed'`, reducing index size and speeding up active-order queries.

### 3. ACID Transaction Management
- **Atomicity & Durability (`COMMIT`):** Combined order creation (`INSERT`) and inventory deduction (`UPDATE`) inside a single `BEGIN ... COMMIT` block.
- **Isolation (`FOR UPDATE`):** Applied row-level locking on target product records to prevent race conditions during stock updates.
- **Rollback Safety (`ROLLBACK`):** Verified that uncommitted stock deductions revert cleanly when a transaction is aborted.

---

## How to Run

1. Open `psql` and connect to the database:
   ```sql
   \c internship_db
