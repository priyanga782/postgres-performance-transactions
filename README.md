# Task 5: PostgreSQL Query Index Tuning, Execution Plans & ACID Transactions

## Overview
This folder contains the SQL implementation and performance analysis for **Task 5**, focusing on optimizing query execution in PostgreSQL (`internship_db`) across a **60,000-row** workload and ensuring data consistency using **ACID transactions**.

---

## Folder Contents

| File | Purpose |
| :--- | :--- |
| [`transaction_scripts.sql`](./transaction_scripts.sql) | End-to-end SQL script covering schema updates, 60,000-row data generation, pre- and post-index `EXPLAIN ANALYZE` queries, index creation, and `COMMIT`/`ROLLBACK` transaction tests. |
| [`optimization_report.md`](./optimization_report.md) | Detailed report comparing execution plans (`Seq Scan` vs. `Index Scan`) and documenting ACID transaction outcomes. |

---

## Implementation Summary

### 1. Schema Enhancements & 60,000-Row Dataset
- Added inventory tracking (`stock_qty`) to the `products` table and configured an auto-incrementing sequence (`orders_order_id_seq`) on `orders.order_id`.
- Seeded **60,000 synthetic order records** into `orders` using `generate_series` with distributed customer IDs, product IDs, dates, and order statuses (`Completed`, `Pending`, `Cancelled`).

### 2. Index Tuning & Execution Plan Analysis (`EXPLAIN ANALYZE`)
Benchmarked query execution before and after creating targeted indexes:
- **B-Tree Index (`idx_orders_customer_id`):** Speeds up single-column filtering on `customer_id`.
- **Composite Index (`idx_orders_customer_date`):** Optimizes multi-condition queries filtering on `(customer_id, order_date)`.
- **Partial Index (`idx_orders_completed_recent`):** Indexes `order_date` only where `order_status = 'Completed'`, reducing index footprint and improving lookup speed for completed orders.

### 3. ACID Transaction Integrity
- **Atomicity & Durability (`COMMIT`):** Executed order insertion (`INSERT`) and inventory reduction (`UPDATE`) inside a single `BEGIN ... COMMIT` block.
- **Isolation (`FOR UPDATE`):** Locked target rows in `products` during stock updates to prevent concurrent race conditions.
- **Rollback Safety (`ROLLBACK`):** Verified that aborted transactions cleanly revert uncommitted inventory changes.

---

## How to Run

1. Open `psql` and connect to the database:
   ```sql
   \c internship_db
