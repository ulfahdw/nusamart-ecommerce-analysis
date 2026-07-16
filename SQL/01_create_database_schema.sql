CREATE DATABASE IF NOT EXISTS nusamart_ecommerce;
USE nusamart_ecommerce;
-- =========================================================================

-- CREATE TABLE --
CREATE TABLE branches (
    branch_id INT NOT NULL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    province VARCHAR(100) NOT NULL,
    island VARCHAR(50) NOT NULL,
    opened_date DATE NOT NULL
);

CREATE TABLE categories (
    category_id INT NOT NULL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    department VARCHAR(100) NOT NULL
);

CREATE TABLE suppliers (
    supplier_id INT NOT NULL PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    supplier_country VARCHAR(100) NOT NULL,
    lead_time_days INT NOT NULL,
    supplier_rating DECIMAL(3,2) NULL
);

CREATE TABLE customers (
    customer_id INT NOT NULL PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    gender VARCHAR(20) NOT NULL,
    birth_date DATE NULL,
    city VARCHAR(100) NOT NULL,
    province VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL,
    customer_segment VARCHAR(50) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone_number VARCHAR(30) NULL
);

CREATE TABLE employees (
    employee_id INT NOT NULL PRIMARY KEY,
    employee_name VARCHAR(150) NOT NULL,
    branch_id INT NOT NULL,
    hire_date DATE NOT NULL,
    job_title VARCHAR(100) NOT NULL,
    employment_status VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    product_id INT NOT NULL PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    cost_price INT NOT NULL,
    list_price INT NOT NULL,
    launch_date DATE NOT NULL,
    is_active TINYINT NOT NULL
);

CREATE TABLE orders (
    order_id INT NOT NULL PRIMARY KEY,
    customer_id INT NOT NULL,
    employee_id INT NOT NULL,
    branch_id INT NOT NULL,
    order_date DATE NOT NULL,
    shipping_date DATE NULL,
    delivered_date DATE NULL,
    order_status VARCHAR(50) NOT NULL,
    sales_channel VARCHAR(50) NOT NULL,
    shipping_fee INT NOT NULL,
    promo_code VARCHAR(50) NULL,
    delivery_days DECIMAL(5,2) NULL
);

CREATE TABLE order_items (
    order_item_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price INT NOT NULL,
    discount_pct INT NOT NULL,
    recorded_line_total INT NOT NULL,
    calculated_line_total INT NOT NULL,
    difference INT NOT NULL,
    is_line_total_valid VARCHAR(10) NOT NULL,
    is_quantity_valid VARCHAR(10) NOT NULL
);

CREATE TABLE payments (
    payment_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(50) NOT NULL,
    amount_paid INT NOT NULL,
    installment_months INT NOT NULL,
    transaction_reference VARCHAR(100) NOT NULL
);

CREATE TABLE reviews (
    review_id INT NOT NULL PRIMARY KEY,
    order_id INT NOT NULL,
    review_score INT NOT NULL,
    review_date DATE NOT NULL,
    delivery_rating INT NOT NULL,
    product_quality_rating INT NOT NULL,
    review_text TEXT NULL,
    is_review_score_valid VARCHAR(10) NOT NULL,
    text_length INT NOT NULL
);

-- =========================================================================
-- Data Clean Up and Type Casting Process --

-- Disable Safe Update Mode
SET SQL_SAFE_UPDATES = 0;

-- =========================================================================
-- 1. SUPPLIERS
-- =========================================================================
ALTER TABLE suppliers MODIFY COLUMN supplier_rating VARCHAR(50) NULL;
UPDATE suppliers 
SET supplier_rating = NULL 
WHERE supplier_rating = 'NaN' OR supplier_rating = '';
-- (import csv)
ALTER TABLE suppliers MODIFY COLUMN supplier_rating DECIMAL(3,2) NULL;
SELECT * FROM suppliers;

-- =========================================================================
-- 2. CUSTOMERS
-- =========================================================================
ALTER TABLE customers MODIFY COLUMN birth_date VARCHAR(50) NULL;
UPDATE customers 
SET phone_number = NULL 
WHERE phone_number = 'NaN' OR phone_number = '';
UPDATE customers 
SET birth_date = NULL 
WHERE birth_date = 'NaN' OR birth_date = '';
-- (import csv)
ALTER TABLE customers MODIFY COLUMN birth_date DATE NULL;
SELECT * FROM customers;

-- =========================================================================
-- 3. ORDERS
-- =========================================================================
ALTER TABLE orders MODIFY COLUMN shipping_date VARCHAR(50) NULL;
ALTER TABLE orders MODIFY COLUMN delivered_date VARCHAR(50) NULL;
ALTER TABLE orders MODIFY COLUMN promo_code VARCHAR(50) NULL;
ALTER TABLE orders MODIFY COLUMN delivery_days VARCHAR(50) NULL;
UPDATE orders SET shipping_date = NULL WHERE shipping_date = 'NaN' OR shipping_date = '';
UPDATE orders SET delivered_date = NULL WHERE delivered_date = 'NaN' OR delivered_date = '';
UPDATE orders SET promo_code = NULL WHERE promo_code = 'NaN' OR promo_code = '';
UPDATE orders SET delivery_days = NULL WHERE delivery_days = 'NaN' OR delivery_days = '';
-- (import csv)
ALTER TABLE orders MODIFY COLUMN shipping_date DATE NULL;
ALTER TABLE orders MODIFY COLUMN delivered_date DATE NULL;
ALTER TABLE orders MODIFY COLUMN delivery_days DECIMAL(5,2) NULL;
SELECT * FROM orders;

-- Enable Safe Update Mode
SET SQL_SAFE_UPDATES = 1;

-- =========================================================================
-- Foreign Key Constraint Creation (Defining Table Relationships) --

ALTER TABLE employees
ADD CONSTRAINT fk_employees_branch
FOREIGN KEY (branch_id) REFERENCES branches(branch_id);

ALTER TABLE products
ADD CONSTRAINT fk_products_category
FOREIGN KEY (category_id) REFERENCES categories(category_id);

ALTER TABLE products
ADD CONSTRAINT fk_products_supplier
FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id);

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customer
FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE orders
ADD CONSTRAINT fk_orders_employee
FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

ALTER TABLE orders
ADD CONSTRAINT fk_orders_branch
FOREIGN KEY (branch_id) REFERENCES branches(branch_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_order
FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_product
FOREIGN KEY (product_id) REFERENCES products(product_id);

ALTER TABLE payments
ADD CONSTRAINT fk_payments_order
FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE reviews
ADD CONSTRAINT fk_reviews_order
FOREIGN KEY (order_id) REFERENCES orders(order_id);