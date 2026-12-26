-- ============================================================================
-- SQL-Based E-Commerce Database Management System (MySQL 8.0+)
-- File: 01_schema.sql
-- Purpose: Database creation, 6 normalized tables, keys, constraints, indexes
-- ============================================================================

DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ecommerce_db;

-- 1. Customers Table
CREATE TABLE customers (
    customer_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(60)  NOT NULL,
    last_name       VARCHAR(60)  NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    phone           VARCHAR(20)  NULL,
    city            VARCHAR(80)  NOT NULL,
    state           VARCHAR(80)  NOT NULL,
    country         VARCHAR(80)  NOT NULL DEFAULT 'India',
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_customer_email CHECK (email LIKE '%@%.%')
) ENGINE=InnoDB;

-- 2. Categories Table (supports self-referencing parent categories)
CREATE TABLE categories (
    category_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name        VARCHAR(100) NOT NULL UNIQUE,
    parent_category_id   INT UNSIGNED NULL,
    description          VARCHAR(255) NULL,
    CONSTRAINT fk_category_parent FOREIGN KEY (parent_category_id)
        REFERENCES categories (category_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. Products Table
CREATE TABLE products (
    product_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id     INT UNSIGNED NOT NULL,
    sku             VARCHAR(40)  NOT NULL UNIQUE,
    product_name    VARCHAR(150) NOT NULL,
    price           DECIMAL(10, 2) NOT NULL,
    stock_quantity  INT NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id)
        REFERENCES categories (category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_product_price CHECK (price >= 0.00),
    CONSTRAINT chk_product_stock CHECK (stock_quantity >= 0)
) ENGINE=InnoDB;

-- 4. Orders Table
CREATE TABLE orders (
    order_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id       INT UNSIGNED NOT NULL,
    order_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status      ENUM('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED')
                      NOT NULL DEFAULT 'PENDING',
    shipping_address  VARCHAR(255) NOT NULL,
    total_amount      DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_order_total CHECK (total_amount >= 0.00)
) ENGINE=InnoDB;

-- 5. Order Items Table (junction table between orders and products)
CREATE TABLE order_items (
    order_item_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id        INT UNSIGNED NOT NULL,
    product_id      INT UNSIGNED NOT NULL,
    quantity        INT UNSIGNED NOT NULL,
    unit_price      DECIMAL(10, 2) NOT NULL,
    line_total      DECIMAL(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_order_item_product FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_item_unit_price CHECK (unit_price >= 0.00)
) ENGINE=InnoDB;

-- 6. Payments Table
CREATE TABLE payments (
    payment_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id        INT UNSIGNED NOT NULL,
    payment_method  ENUM('CREDIT_CARD', 'DEBIT_CARD', 'UPI', 'NET_BANKING', 'COD') NOT NULL,
    payment_status  ENUM('INITIATED', 'COMPLETED', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'INITIATED',
    amount          DECIMAL(12, 2) NOT NULL,
    transaction_ref VARCHAR(100) NULL UNIQUE,
    paid_at         DATETIME NULL,
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount > 0.00)
) ENGINE=InnoDB;

-- Indexes for query optimization
CREATE INDEX idx_customers_city_state ON customers (city, state);
CREATE INDEX idx_products_category_price ON products (category_id, price);
CREATE INDEX idx_orders_customer_date ON orders (customer_id, order_date);
CREATE INDEX idx_orders_status ON orders (order_status);
CREATE INDEX idx_order_items_product ON order_items (product_id);
CREATE INDEX idx_payments_status_paid_at ON payments (payment_status, paid_at);


-- ============================================================================
-- File: 02_seed_data.sql
-- Purpose: Insert sample records across all 6 tables (including a zero-order customer)
-- ============================================================================

USE ecommerce_db;

INSERT INTO customers (first_name, last_name, email, phone, city, state, country) VALUES
('Aarav', 'Sharma', 'aarav.sharma@example.com', '+91-9811100001', 'Gurugram', 'Haryana', 'India'),
('Priya', 'Nair', 'priya.nair@example.com', '+91-9811100002', 'Bengaluru', 'Karnataka', 'India'),
('Rohan', 'Verma', 'rohan.verma@example.com', '+91-9811100003', 'Mumbai', 'Maharashtra', 'India'),
('Ananya', 'Iyer', 'ananya.iyer@example.com', '+91-9811100004', 'Chennai', 'Tamil Nadu', 'India'),
('Kabir', 'Mehta', 'kabir.mehta@example.com', '+91-9811100005', 'New Delhi', 'Delhi', 'India'),
('Sneha', 'Kulkarni', 'sneha.kulkarni@example.com', '+91-9811100006', 'Pune', 'Maharashtra', 'India');

INSERT INTO categories (category_name, parent_category_id, description) VALUES
('Electronics', NULL, 'Devices, gadgets, and accessories'),
('Home & Kitchen', NULL, 'Appliances, cookware, and home essentials'),
('Books', NULL, 'Technical, fiction, and reference books'),
('Laptops & Accessories', 1, 'Laptops, keyboards, mice, and hubs'),
('Audio', 1, 'Headphones, earbuds, and speakers'),
('Coffee & Tea', 2, 'Brewers, grinders, and specialty blends');

INSERT INTO products (category_id, sku, product_name, price, stock_quantity, is_active) VALUES
(4, 'SKU-LAP-101', 'ProBook 14 Laptop', 68999.00, 15, TRUE),
(4, 'SKU-KEY-102', 'Mechanical Wireless Keyboard', 5499.00, 40, TRUE),
(5, 'SKU-AUD-201', 'NoiseCancel Over-Ear Headphones', 12999.00, 25, TRUE),
(6, 'SKU-COF-301', 'Pour-Over Glass Coffee Maker', 2499.00, 50, TRUE),
(2, 'SKU-KIT-302', 'Stainless Steel Electric Kettle', 1899.00, 35, TRUE),
(3, 'SKU-BOK-401', 'Designing Data-Intensive Systems', 1499.00, 60, TRUE),
(3, 'SKU-BOK-402', 'SQL Performance Explained', 999.00, 5, TRUE);

INSERT INTO orders (customer_id, order_date, order_status, shipping_address, total_amount) VALUES
(1, '2026-11-05 10:15:00', 'DELIVERED', 'DLF Phase 3, Gurugram, HR', 74498.00),
(2, '2026-11-12 14:30:00', 'DELIVERED', 'Indiranagar, Bengaluru, KA', 14498.00),
(3, '2026-11-20 09:45:00', 'SHIPPED', 'Bandra West, Mumbai, MH', 12999.00),
(4, '2026-12-01 16:20:00', 'CONFIRMED', 'Adyar, Chennai, TN', 4398.00),
(5, '2026-12-10 11:05:00', 'PENDING', 'Saket, New Delhi, DL', 999.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 68999.00),
(1, 2, 1, 5499.00),
(2, 3, 1, 12999.00),
(2, 6, 1, 1499.00),
(3, 3, 1, 12999.00),
(4, 4, 1, 2499.00),
(4, 5, 1, 1899.00),
(5, 7, 1, 999.00);

INSERT INTO payments (order_id, payment_method, payment_status, amount, transaction_ref, paid_at) VALUES
(1, 'CREDIT_CARD', 'COMPLETED', 74498.00, 'TXN-20261105-001', '2026-11-05 10:17:00'),
(2, 'UPI', 'COMPLETED', 14498.00, 'TXN-20261112-002', '2026-11-12 14:32:00'),
(3, 'DEBIT_CARD', 'COMPLETED', 12999.00, 'TXN-20261120-003', '2026-11-20 09:48:00'),
(4, 'NET_BANKING', 'COMPLETED', 4398.00, 'TXN-20261201-004', '2026-12-01 16:25:00'),
(5, 'UPI', 'INITIATED', 999.00, 'TXN-20261210-005', NULL);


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
