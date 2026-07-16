-- =====================================================
-- NUSAMART DATA VALIDATION
-- Purpose: Validate imported cleaned CSV files in MySQL
-- =====================================================

USE nusamart_ecommerce;

-- =====================================================
-- 1. ROW COUNT CHECK
-- =====================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'branches', COUNT(*) FROM branches
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;


-- =====================================================
-- 2. DUPLICATE PRIMARY KEY CHECK
-- Expected result: 0 rows for each query
-- =====================================================

SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT category_id, COUNT(*) AS duplicate_count
FROM categories
GROUP BY category_id
HAVING COUNT(*) > 1;

SELECT supplier_id, COUNT(*) AS duplicate_count
FROM suppliers
GROUP BY supplier_id
HAVING COUNT(*) > 1;

SELECT branch_id, COUNT(*) AS duplicate_count
FROM branches
GROUP BY branch_id
HAVING COUNT(*) > 1;

SELECT employee_id, COUNT(*) AS duplicate_count
FROM employees
GROUP BY employee_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_item_id, COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;

SELECT payment_id, COUNT(*) AS duplicate_count
FROM payments
GROUP BY payment_id
HAVING COUNT(*) > 1;

SELECT review_id, COUNT(*) AS duplicate_count
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1;


-- =====================================================
-- 3. FOREIGN KEY / RELATIONSHIP CHECK
-- Expected result: 0 rows for each query
-- =====================================================

-- Orders without valid customer
SELECT o.*
FROM orders o
LEFT JOIN customers c 
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Orders without valid branch
SELECT o.*
FROM orders o
LEFT JOIN branches b 
    ON o.branch_id = b.branch_id
WHERE b.branch_id IS NULL;

-- Orders without valid employee
SELECT o.*
FROM orders o
LEFT JOIN employees e 
    ON o.employee_id = e.employee_id
WHERE e.employee_id IS NULL;

-- Products without valid category
SELECT p.*
FROM products p
LEFT JOIN categories c 
    ON p.category_id = c.category_id
WHERE c.category_id IS NULL;

-- Products without valid supplier
SELECT p.*
FROM products p
LEFT JOIN suppliers s 
    ON p.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;

-- Order items without valid order
SELECT oi.*
FROM order_items oi
LEFT JOIN orders o 
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order items without valid product
SELECT oi.*
FROM order_items oi
LEFT JOIN products p 
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Payments without valid order
SELECT pay.*
FROM payments pay
LEFT JOIN orders o 
    ON pay.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Reviews without valid order
SELECT r.*
FROM reviews r
LEFT JOIN orders o 
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- =====================================================
-- 4. NULL CHECK ON IMPORTANT COLUMNS
-- Expected result: 0 rows, except nullable columns
-- =====================================================

SELECT *
FROM customers
WHERE customer_id IS NULL
   OR customer_name IS NULL
   OR gender IS NULL
   OR city IS NULL;

SELECT *
FROM categories
WHERE category_id IS NULL
   OR category_name IS NULL;

SELECT *
FROM suppliers
WHERE supplier_id IS NULL
   OR supplier_name IS NULL;

SELECT *
FROM branches
WHERE branch_id IS NULL
   OR branch_name IS NULL
   OR city IS NULL;

SELECT *
FROM employees
WHERE employee_id IS NULL
   OR employee_name IS NULL
   OR branch_id IS NULL;

SELECT *
FROM products
WHERE product_id IS NULL
   OR product_name IS NULL
   OR category_id IS NULL
   OR supplier_id IS NULL
   OR list_price IS NULL;

SELECT *
FROM orders
WHERE order_id IS NULL
   OR customer_id IS NULL
   OR employee_id IS NULL
   OR branch_id IS NULL
   OR order_date IS NULL
   OR order_status IS NULL;

SELECT *
FROM order_items
WHERE order_item_id IS NULL
   OR order_id IS NULL
   OR product_id IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL;

SELECT *
FROM payments
WHERE payment_id IS NULL
   OR order_id IS NULL
   OR payment_method IS NULL
   OR payment_status IS NULL;

-- =====================================================
-- 5. NUMERIC VALUE CHECK
-- Expected result: 0 rows
-- =====================================================

SELECT *
FROM products
WHERE list_price < 0;

SELECT *
FROM order_items
WHERE quantity <= 0
   OR unit_price < 0;

SELECT *
FROM payments
WHERE amount_paid < 0;

SELECT *
FROM reviews
WHERE review_score < 1
   OR review_score > 5;


-- =====================================================
-- 6. DATE LOGIC CHECK
-- Expected result: 0 rows, except business-valid pending deliveries
-- =====================================================

-- Shipping date earlier than order date
SELECT *
FROM orders
WHERE shipping_date IS NOT NULL
  AND shipping_date < order_date;

-- Delivered date earlier than shipping date
SELECT *
FROM orders
WHERE delivered_date IS NOT NULL
  AND shipping_date IS NOT NULL
  AND delivered_date < shipping_date;

-- Delivered date earlier than order date
SELECT *
FROM orders
WHERE delivered_date IS NOT NULL
  AND delivered_date < order_date;

-- Payment date earlier than order date
SELECT pay.*, o.order_date
FROM payments pay
JOIN orders o
    ON pay.order_id = o.order_id
WHERE pay.payment_date IS NOT NULL
  AND pay.payment_date < o.order_date;


-- =====================================================
-- 7. STATUS VALUE CHECK
-- Adjust values if your dataset uses different labels
-- Expected result: 0 rows
-- =====================================================

SELECT DISTINCT order_status
FROM orders;

SELECT DISTINCT payment_status
FROM payments;

SELECT DISTINCT payment_method
FROM payments;

-- Invalid order status
SELECT *
FROM orders
WHERE order_status NOT IN ('Completed', 'Cancelled', 'Pending', 'Processing', 'Shipped', 'Delivered', 'Returned');

-- Invalid payment status
SELECT *
FROM payments
WHERE payment_status NOT IN ('Paid', 'Unpaid', 'Pending', 'Failed', 'Refunded', 'Cancelled');

-- Invalid payment method
SELECT *
FROM payments
WHERE payment_method NOT IN ('Cash', 'Credit Card', 'Debit Card', 'Bank Transfer', 'E-Wallet', 'QRIS', 'Virtual Account', 'Paylater');


-- =====================================================
-- 8. BASIC BUSINESS CONSISTENCY CHECK
-- =====================================================

-- Orders without order items
SELECT o.*
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- Completed orders without successful payment
SELECT o.*
FROM orders o
LEFT JOIN payments pay
    ON o.order_id = pay.order_id
WHERE o.order_status = 'Completed'
  AND (pay.payment_id IS NULL OR pay.payment_status NOT IN ('Paid'));

-- Reviews for cancelled orders
SELECT r.*, o.order_status
FROM reviews r
JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_status = 'Cancelled';


-- =====================================================
-- 9. IMPORT SUMMARY CHECK
-- =====================================================

SELECT 
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers_with_orders,
    COUNT(DISTINCT oi.product_id) AS total_products_sold,
    SUM(oi.quantity) AS total_items_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id;
