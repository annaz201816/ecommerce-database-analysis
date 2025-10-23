-- =============================================
-- E-Commerce Project SQL Script (Updated)
-- =============================================

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- 2. Drop tables if they already exist (for reusability)
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS raw_sales;

-- 3. Table: Transactions (from smayanj dataset)
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    customer_id INT,
    product_id VARCHAR(20),
    product_category VARCHAR(100),
    payment_method VARCHAR(50),
    amount DECIMAL(10, 2),
    date DATE
);

-- 4. Table: Raw Sales (from carrie1 dataset)
CREATE TABLE IF NOT EXISTS raw_sales (
    invoice_no VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INT,
    invoice_date DATETIME,
    unit_price DECIMAL(10, 2),
    customer_id INT,
    country VARCHAR(100),
    PRIMARY KEY (invoice_no, stock_code)
);

-- 5. Recreate indexes (ignore if they already exist)
-- Note: MySQL doesn't support IF EXISTS for CREATE INDEX
-- If re-running, ensure index doesn't already exist or drop manually if needed
CREATE INDEX idx_transactions_customer ON transactions(customer_id);
CREATE INDEX idx_sales_customer ON raw_sales(customer_id);

-- =============================================
-- Data Exploration Queries and Views
-- =============================================

-- Top 5 Customers by Total Spend
SELECT customer_id, SUM(amount) AS total_spent
FROM transactions
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;

-- Most Popular Product Categories
SELECT product_category, COUNT(*) AS purchases
FROM transactions
GROUP BY product_category
ORDER BY purchases DESC;

-- Total Revenue by Payment Method
SELECT payment_method, SUM(amount) AS total_revenue
FROM transactions
GROUP BY payment_method;

-- Total Quantity Sold per Product
SELECT stock_code, description, SUM(quantity) AS total_sold
FROM raw_sales
GROUP BY stock_code, description
ORDER BY total_sold DESC
LIMIT 10;

-- Sales by Country
SELECT country, SUM(quantity * unit_price) AS revenue
FROM raw_sales
GROUP BY country
ORDER BY revenue DESC;

-- View: High-Value Transactions
CREATE VIEW high_value_transactions AS
SELECT *
FROM transactions
WHERE amount > 500;

-- Monthly Revenue
SELECT DATE_FORMAT(date, '%Y-%m') AS month, SUM(amount) AS monthly_revenue
FROM transactions
GROUP BY month
ORDER BY month;

-- Customers in Both Datasets
SELECT DISTINCT t.customer_id
FROM transactions t
JOIN raw_sales r ON t.customer_id = r.customer_id;

-- Average Spend per Customer
SELECT customer_id, 
       (SELECT AVG(amount) 
        FROM transactions t2 
        WHERE t2.customer_id = t1.customer_id) AS avg_spent
FROM transactions t1
GROUP BY customer_id;

-- Top Products by Revenue
SELECT stock_code, description, 
       SUM(quantity * unit_price) AS total_revenue
FROM raw_sales
GROUP BY stock_code, description
ORDER BY total_revenue DESC
LIMIT 10;
