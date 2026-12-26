-- ============================================================================
-- File: 04_business_reports.sql
-- Purpose: Required business reports for AI Certification Hub submission
-- ============================================================================

USE ecommerce_db;

-- Report 1: Customer order history
SELECT
    cu.customer_id,
    CONCAT(cu.first_name, ' ', cu.last_name) AS customer_name,
    cu.email,
    o.order_id,
    o.order_date,
    o.order_status,
    o.total_amount
FROM customers cu
LEFT JOIN orders o ON cu.customer_id = o.customer_id
ORDER BY cu.customer_id, o.order_date DESC;

-- Report 2: Product-wise sales
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    COALESCE(SUM(oi.quantity), 0) AS units_sold,
    COALESCE(SUM(oi.line_total), 0.00) AS total_sales_amount
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.sku, p.product_name
ORDER BY total_sales_amount DESC;

-- Report 3: Total revenue (completed payments vs. all orders)
SELECT
    COALESCE(SUM(CASE WHEN payment_status = 'COMPLETED' THEN amount ELSE 0 END), 0.00) AS completed_revenue,
    COALESCE(SUM(amount), 0.00) AS total_payment_volume,
    COUNT(CASE WHEN payment_status = 'COMPLETED' THEN 1 END) AS completed_payments_count
FROM payments;

-- Report 4: Category-wise product sales
SELECT
    c.category_id,
    c.category_name,
    COUNT(DISTINCT p.product_id) AS products_in_category,
    COALESCE(SUM(oi.quantity), 0) AS units_sold,
    COALESCE(SUM(oi.line_total), 0.00) AS category_revenue
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY c.category_id, c.category_name
ORDER BY category_revenue DESC;

-- Report 5: Top-selling products (by units sold and revenue)
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.line_total) AS revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.sku, p.product_name
ORDER BY units_sold DESC, revenue DESC
LIMIT 5;

-- Report 6: Customers with no orders
SELECT
    cu.customer_id,
    CONCAT(cu.first_name, ' ', cu.last_name) AS customer_name,
    cu.email,
    cu.city,
    cu.state
FROM customers cu
LEFT JOIN orders o ON cu.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Report 7: Orders with payment details
SELECT
    o.order_id,
    o.order_date,
    CONCAT(cu.first_name, ' ', cu.last_name) AS customer_name,
    o.order_status,
    o.total_amount AS order_total,
    p.payment_id,
    p.payment_method,
    p.payment_status,
    p.amount AS payment_amount,
    p.transaction_ref,
    p.paid_at
FROM orders o
INNER JOIN customers cu ON o.customer_id = cu.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
ORDER BY o.order_id;
