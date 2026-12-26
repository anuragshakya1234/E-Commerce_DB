# Project Documentation — SQL-Based E-Commerce Database Management System

## 1. Database Design & Normalization
The database `ecommerce_db` is implemented in MySQL 8.0+ using the `InnoDB` engine and `utf8mb4_unicode_ci` collation. It is normalized to 3NF across six tables:
- `customers`: Customer profile, contact info, location, and timestamps (`UNIQUE` email, `CHECK` format constraint).
- `categories`: Product categories with a self-referencing `parent_category_id` foreign key (`ON DELETE SET NULL`) to support hierarchical subcategories.
- `products`: Catalog items with `sku`, `price`, `stock_quantity`, and `is_active` flags (`CHECK` constraints on non-negative price and stock).
- `orders`: Customer orders with `ENUM` status workflow (`PENDING`, `CONFIRMED`, `SHIPPED`, `DELIVERED`, `CANCELLED`).
- `order_items`: Junction table resolving the many-to-many relationship between `orders` and `products`, with a stored generated column `line_total = quantity * unit_price` and composite uniqueness on `(order_id, product_id)`.
- `payments`: Payment records linked to `orders` with payment method/status enums and unique `transaction_ref`.

## 2. Table Relationships & Referential Integrity
- `categories.parent_category_id -> categories.category_id` (1:N self-reference)
- `products.category_id -> categories.category_id` (N:1, `ON DELETE RESTRICT`)
- `orders.customer_id -> customers.customer_id` (N:1, `ON DELETE RESTRICT`)
- `order_items.order_id -> orders.order_id` (N:1, `ON DELETE CASCADE`)
- `order_items.product_id -> products.product_id` (N:1, `ON DELETE RESTRICT`)
- `payments.order_id -> orders.order_id` (N:1, `ON DELETE RESTRICT`)

## 3. SQL Concepts & Performance
- **Constraints**: Primary keys, foreign keys, `UNIQUE`, `CHECK`, `NOT NULL`, and `DEFAULT`.
- **Querying**: Filtering (`WHERE`, `BETWEEN`), sorting (`ORDER BY`), updates (`UPDATE`), aggregates (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), `GROUP BY`/`HAVING`, `INNER JOIN`/`LEFT JOIN`, and scalar/`IN`/correlated subqueries.
- **Indexes**: Composite and single-column indexes on `customers`, `products`, `orders`, `order_items`, and `payments`, verified with `SHOW INDEX` and `EXPLAIN`.
- **Transactions**: `START TRANSACTION`, `SAVEPOINT`, `ROLLBACK`, and `COMMIT` for atomic order placement and inventory consistency.

## 4. Key Findings & Verification Notes
- Initial seed data includes 6 customers (5 with orders, 1 zero-order customer for `LEFT JOIN` / churn reporting), 6 categories, 7 products, 5 orders, 8 order items, and 5 payments.
- Transaction verification confirmed `rolled_back_orders_for_c6 = 0` after the simulated failure rollback, followed by a committed order (`order_id = 7` after auto-increment consumption from the rolled-back attempt, `total_amount = 1499.00`, `payment_status = COMPLETED`, `transaction_ref = TXN-20261226-006`).
- Place your PNG/JPG execution screenshots in `screenshots/` before uploading the ZIP to AI Certification Hub.
