-- ============================================================================
-- File: 03_queries_analytics.sql
-- Purpose: CRUD, filtering, sorting, aggregates, GROUP BY/HAVING, JOINs, subqueries
-- ============================================================================

USE ecommerce_db;

-- 1. Retrieval, Filtering, Sorting, and Update Operations
SELECT customer_id, CONCAT(first_name, ' ', last_name) AS customer_name, city, state
FROM customers
WHERE state = 'Maharashtra'
ORDER BY last_name ASC;

SELECT product_id, sku, product_name, price, stock_quantity
FROM products
WHERE is_active = TRUE AND price BETWEEN 1000.00 AND 20000.00
ORDER BY price DESC;

UPDATE products
SET stock_quantity = stock_quantity + 10
WHERE sku = 'SKU-BOK-402';

-- 2. Aggregate Functions: COUNT(), SUM(), AVG(), MIN(), MAX()
SELECT
    COUNT(*) AS total_products,
    SUM(stock_quantity) AS total_units_in_stock,
    ROUND(AVG(price), 2) AS avg_product_price,
    MIN(price) AS lowest_price,
    MAX(price) AS highest_price
FROM products;

-- 3. GROUP BY and HAVING Reports
SELECT
    c.category_name,
    COUNT(p.product_id) AS product_count,
    SUM(oi.line_total) AS gross_revenue
FROM categories c
JOIN products p ON c.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY c.category_id, c.category_name
HAVING COALESCE(SUM(oi.line_total), 0) >= 5000.00
ORDER BY gross_revenue DESC;

-- 4. INNER JOIN and LEFT JOIN
SELECT
    o.order_id,
    o.order_date,
    CONCAT(cu.first_name, ' ', cu.last_name) AS customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.line_total,
    o.order_status
FROM orders o
INNER JOIN customers cu ON o.customer_id = cu.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_date DESC;

SELECT
    cu.customer_id,
    CONCAT(cu.first_name, ' ', cu.last_name) AS customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0.00) AS total_spent
FROM customers cu
LEFT JOIN orders o ON cu.customer_id = o.customer_id
GROUP BY cu.customer_id, customer_name
ORDER BY total_spent DESC;

-- 5. Subqueries
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

SELECT customer_id, first_name, last_name, email
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT o.customer_id
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.payment_status = 'COMPLETED'
);

SELECT p.product_id, p.category_id, p.product_name, p.price
FROM products p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM products p2
    WHERE p2.category_id = p.category_id
);

-- 6. Index Inspection & EXPLAIN Check
SHOW INDEX FROM orders;
EXPLAIN SELECT o.order_id, o.order_status, o.total_amount
FROM orders o
WHERE o.customer_id = 1 AND o.order_status = 'DELIVERED';
