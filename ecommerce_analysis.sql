CREATE DATABASE IF NOT EXISTS ecommerce_analytics;
USE ecommerce_analytics;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    category VARCHAR(50),
    product_name VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers VALUES
(1, 'Aarav Sharma', 'Bengaluru', '2026-01-05'),
(2, 'Priya Nair', 'Hyderabad', '2026-01-12'),
(3, 'Rohan Verma', 'Bengaluru', '2026-02-03'),
(4, 'Sneha Reddy', 'Chennai', '2026-02-18'),
(5, 'Karthik Rao', 'Mumbai', '2026-03-02'),
(6, 'Ananya Iyer', 'Bengaluru', '2026-03-14'),
(7, 'Vikram Joshi', 'Pune', '2026-04-01'),
(8, 'Meera Menon', 'Hyderabad', '2026-04-10');

INSERT INTO orders VALUES
(101, 1, '2026-01-10', 'Delivered', 4500.00),
(102, 2, '2026-01-15', 'Delivered', 2200.00),
(103, 1, '2026-02-14', 'Delivered', 3800.00),
(104, 3, '2026-02-20', 'Delivered', 6100.00),
(105, 4, '2026-02-25', 'Cancelled', 1500.00),
(106, 2, '2026-03-05', 'Delivered', 2900.00),
(107, 5, '2026-03-10', 'Delivered', 7200.00),
(108, 6, '2026-03-22', 'Delivered', 3100.00),
(109, 1, '2026-04-02', 'Delivered', 5400.00),
(110, 3, '2026-04-12', 'Delivered', 4200.00),
(111, 7, '2026-04-18', 'Delivered', 8900.00),
(112, 8, '2026-04-25', 'Delivered', 1900.00);

INSERT INTO order_items VALUES
(1, 101, 'Electronics', 'Wireless Mouse', 2, 1250.00),
(2, 101, 'Accessories', 'Laptop Stand', 1, 2000.00),
(3, 102, 'Home Office', 'Desk Lamp', 1, 2200.00),
(4, 103, 'Electronics', 'Mechanical Keyboard', 1, 3800.00),
(5, 104, 'Electronics', 'Noise-Cancelling Headphones', 1, 6100.00),
(6, 106, 'Accessories', 'USB-C Hub', 1, 2900.00),
(7, 107, 'Electronics', '24-inch Monitor', 1, 7200.00),
(8, 108, 'Home Office', 'Ergonomic Cushion', 2, 1550.00),
(9, 109, 'Electronics', 'Portable SSD 1TB', 1, 5400.00),
(10, 110, 'Accessories', 'Webcam HD', 1, 4200.00),
(11, 111, 'Electronics', '27-inch Monitor', 1, 8900.00),
(12, 112, 'Home Office', 'Desk Organizer', 1, 1900.00);

-- 1. Month-over-Month (MoM) Revenue Growth using CTE + LAG()
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        SUM(total_amount) AS revenue,
        COUNT(order_id) AS total_orders
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY 1
)
SELECT 
    order_month,
    revenue,
    LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(((revenue - LAG(revenue) OVER (ORDER BY order_month)) / 
           LAG(revenue) OVER (ORDER BY order_month)) * 100, 2) AS mom_growth_pct
FROM monthly_sales;

-- 2. Top-Performing Product Categories Ranked by Revenue using DENSE_RANK()
SELECT 
    oi.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    COUNT(DISTINCT o.order_id) AS order_count,
    DENSE_RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS revenue_rank
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY oi.category;

-- 3. Customer Repeat Purchase Rate & Lifetime Value (LTV)
WITH customer_orders AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.city,
        COUNT(o.order_id) AS completed_orders,
        COALESCE(SUM(o.total_amount), 0) AS lifetime_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name, c.city
)
SELECT 
    city,
    COUNT(customer_id) AS total_customers,
    SUM(CASE WHEN completed_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(SUM(CASE WHEN completed_orders > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(customer_id), 2) AS repeat_rate_pct,
    ROUND(AVG(lifetime_value), 2) AS avg_customer_ltv
FROM customer_orders
GROUP BY city
ORDER BY avg_customer_ltv DESC;