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
