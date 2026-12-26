-- ============================================================================
-- File: 05_transactions.sql
-- Purpose: Demonstrate COMMIT and ROLLBACK transaction workflows
-- ============================================================================

USE ecommerce_db;

-- Scenario A: ROLLBACK (simulated failed order / stock abort)
START TRANSACTION;

SAVEPOINT before_order_attempt;

UPDATE products
SET stock_quantity = stock_quantity - 2
WHERE product_id = 1 AND stock_quantity >= 2;

INSERT INTO orders (customer_id, order_status, shipping_address, total_amount)
VALUES (6, 'PENDING', 'Kothrud, Pune, MH', 137998.00);

ROLLBACK TO SAVEPOINT before_order_attempt;
ROLLBACK;

SELECT COUNT(*) AS rolled_back_orders_for_c6
FROM orders
WHERE customer_id = 6;

-- Scenario B: COMMIT (atomic order, order_item, stock decrement, and payment)
START TRANSACTION;

INSERT INTO orders (customer_id, order_status, shipping_address, total_amount)
VALUES (6, 'CONFIRMED', 'Kothrud, Pune, MH', 1499.00);

SET @new_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (@new_order_id, 6, 1, 1499.00);

UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 6 AND stock_quantity >= 1;

INSERT INTO payments (order_id, payment_method, payment_status, amount, transaction_ref, paid_at)
VALUES (@new_order_id, 'UPI', 'COMPLETED', 1499.00, 'TXN-20261226-006', NOW());

COMMIT;

SELECT o.order_id, o.customer_id, o.order_status, o.total_amount, p.payment_status, p.transaction_ref
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_id = @new_order_id;
