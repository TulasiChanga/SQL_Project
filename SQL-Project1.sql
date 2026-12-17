create database final_project;

use final_project;

-- 2. CUSTOMERS TABLE
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10),
    age INT,
    city VARCHAR(50),
    customer_segment VARCHAR(20),
    registration_date DATE
);

-- 3. PRODUCTS TABLE
CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    sub_category VARCHAR(100),
    product_status VARCHAR(20)
);

-- 4. STORES TABLE
CREATE TABLE stores (
    store_id VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(150) NOT NULL,
    city VARCHAR(50),
    store_type VARCHAR(20),
    opening_date DATE,
    store_status VARCHAR(20)
);

-- 5. ORDERS TABLE
CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    store_id VARCHAR(10) NOT NULL,
    order_date DATE,
    order_status VARCHAR(20),
    payment_method VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

-- 6. ORDER ITEMS TABLE
CREATE TABLE order_items (
    order_item_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(10) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);



-- 7. DATA VERIFICATION
SHOW TABLES;
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM stores;
SELECT * FROM orders;
SELECT * FROM order_items;


SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM stores;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;


-- SPRINT 3: BASIC DATA ANALYSIS

-- 8. TOTAL CUSTOMERS, PRODUCTS, STORES AND ORDERS
SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(*) AS total_stores FROM stores;
SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_order_items FROM order_items;


-- 9. CUSTOMER SEGMENTS AND CITIES
SELECT DISTINCT customer_segment FROM customers;
SELECT COUNT(DISTINCT city) AS total_cities FROM customers;
SELECT city, COUNT(*) AS customers
FROM customers GROUP BY city;


-- 10. PRODUCT AND STORE INFORMATION
SELECT DISTINCT category FROM products;
SELECT product_status, COUNT(*) FROM products
GROUP BY product_status;
SELECT store_status, COUNT(*) FROM stores
GROUP BY store_status;
SELECT DISTINCT store_type FROM stores;



-- 11. ORDER AND PAYMENT INFORMATION
SELECT DISTINCT order_status FROM orders;
SELECT DISTINCT payment_method FROM orders;
SELECT SUM(quantity) AS total_quantity FROM order_items;
SELECT SUM(line_total) AS total_purchase_value FROM order_items;


-- SPRINT 4.1: CUSTOMER PURCHASE BEHAVIOUR

-- 12. CUSTOMERS WITH MOST ORDERS
SELECT c.customer_id, c.customer_name,
COUNT(o.order_id) AS total_orders
FROM customers c LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_orders DESC;


-- 13. CUSTOMER PURCHASE VALUE
SELECT c.customer_name,
SUM(oi.line_total) AS purchase_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
ORDER BY purchase_value DESC;


-- 14. PURCHASE BY CUSTOMER SEGMENT
SELECT c.customer_segment,
COUNT(DISTINCT o.order_id) AS total_orders,
SUM(oi.line_total) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_segment;


-- 15. CITY-WISE PURCHASE
SELECT c.city, SUM(oi.line_total) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.city ORDER BY revenue DESC;



-- SPRINT 4.2: PRODUCT PERFORMANCE

-- 16. TOP SELLING PRODUCTS
SELECT p.product_name, SUM(oi.quantity) AS total_quantity,
SUM(oi.line_total) AS revenue
FROM products p JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;


-- 17. CATEGORY-WISE REVENUE
SELECT p.category, SUM(oi.line_total) AS revenue,
SUM(oi.quantity) AS quantity_sold
FROM products p JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category ORDER BY revenue DESC;


-- 18. SUB-CATEGORY PERFORMANCE
SELECT category, sub_category,
SUM(line_total) AS revenue
FROM products p JOIN order_items oi
ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY category, sub_category
ORDER BY revenue DESC;



-- 19. PRODUCTS WITH NO PURCHASES
SELECT p.product_id, p.product_name
FROM products p LEFT JOIN order_items oi
ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;


-- 20. DISCONTINUED PRODUCTS WITH SALES
SELECT p.product_name, SUM(oi.quantity) AS quantity_sold
FROM products p JOIN order_items oi
ON p.product_id = oi.product_id
WHERE p.product_status = 'Discontinued'
GROUP BY p.product_id, p.product_name;


-- SPRINT 4.3: STORE PERFORMANCE

-- 21. STORE-WISE REVENUE
SELECT s.store_name, s.city,
COUNT(DISTINCT o.order_id) AS total_orders,
SUM(oi.line_total) AS revenue
FROM stores s JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY s.store_id, s.store_name, s.city
ORDER BY revenue DESC;


-- 22. STORE TYPE PERFORMANCE
SELECT s.store_type, COUNT(DISTINCT o.order_id) AS orders,
SUM(oi.line_total) AS revenue
FROM stores s JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY s.store_type;



-- 23. UNIQUE CUSTOMERS PER STORE
SELECT s.store_name,
COUNT(DISTINCT o.customer_id) AS unique_customers
FROM stores s JOIN orders o ON s.store_id = o.store_id
GROUP BY s.store_id, s.store_name
ORDER BY unique_customers DESC;

-- SPRINT 4.4: ORDER AND PAYMENT ANALYSIS

-- 24. ORDER STATUS ANALYSIS
SELECT order_status, COUNT(*) AS total_orders
FROM orders GROUP BY order_status;


-- 25. PAYMENT METHOD ANALYSIS
SELECT o.payment_method,
COUNT(DISTINCT o.order_id) AS total_orders,
SUM(oi.line_total) AS revenue
FROM orders o JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.payment_method
ORDER BY revenue DESC;


-- 26. MONTHLY SALES ANALYSIS
SELECT YEAR(o.order_date) AS sales_year,
MONTH(o.order_date) AS sales_month,
SUM(oi.line_total) AS monthly_revenue
FROM orders o JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY sales_year, sales_month;


-- 27. CANCELLED ORDERS BY STORE
SELECT s.store_name, COUNT(o.order_id) AS cancelled_orders
FROM stores s JOIN orders o ON s.store_id = o.store_id
WHERE o.order_status = 'Cancelled'
GROUP BY s.store_name ORDER BY cancelled_orders DESC;


-- SPRINT 4.5: BUSINESS OPPORTUNITIES

-- 28. HIGH VALUE CUSTOMERS
SELECT c.customer_name,
SUM(oi.line_total) AS total_purchase
FROM customers c JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
HAVING total_purchase > 10000
ORDER BY total_purchase DESC;


-- 29. CUSTOMERS WITHOUT ORDERS
SELECT c.customer_id, c.customer_name
FROM customers c LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- 30. FINAL BUSINESS SUMMARY
SELECT
COUNT(DISTINCT o.order_id) AS total_orders,
COUNT(DISTINCT o.customer_id) AS total_customers,
SUM(CASE WHEN o.order_status = 'Completed'
THEN oi.line_total ELSE 0 END) AS completed_revenue,
COUNT(DISTINCT CASE WHEN o.order_status = 'Cancelled'
THEN o.order_id END) AS cancelled_orders
FROM orders o LEFT JOIN order_items oi
ON o.order_id = oi.order_id;


SELECT
    p.product_name AS Product_Name,
    SUM(oi.quantity) AS Quantity_Sold,
    SUM(oi.line_total) AS Revenue
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    Quantity_Sold DESC
LIMIT 3;


SELECT
    p.category AS Category,
    SUM(oi.quantity) AS Quantity_Sold,
    SUM(oi.line_total) AS Revenue
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY Revenue DESC
limit 2;


SELECT
    p.sub_category AS Sub_Category,
    SUM(oi.line_total) AS Revenue
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.sub_category
ORDER BY Revenue DESC
limit 2;


SELECT
    p.product_id AS Product_ID,
    p.product_name AS Product_Name
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

SELECT
    p.product_name AS Product_Name,
    SUM(oi.quantity) AS Quantity_Sold
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
INNER JOIN orders o
    ON oi.order_id = o.order_id
WHERE p.product_status = 'Discontinued'
  AND o.order_status = 'Completed'
GROUP BY
    p.product_id,
    p.product_name
ORDER BY Quantity_Sold DESC
limit 2;


SELECT
    s.store_id,
    s.store_name,
    SUM(oi.line_total) AS total_revenue
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY s.store_id, s.store_name
ORDER BY total_revenue DESC
limit 1;


SELECT
    s.store_id,
    s.store_name,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
WHERE s.store_id = 'S014'
GROUP BY
    s.store_id,
    s.store_name
ORDER BY total_orders DESC;


SELECT
    s.store_id,
    s.store_name,
    COUNT(o.order_id) AS cancelled_orders
FROM stores s
LEFT JOIN orders o
    ON s.store_id = o.store_id
    AND o.order_status = 'Cancelled'
WHERE s.store_id = 'S014'
GROUP BY
    s.store_id,
    s.store_name;
    
    
SELECT
    s.store_id,
    s.store_name,
    s.city,
    SUM(oi.line_total) AS total_revenue,
    RANK() OVER (
        ORDER BY SUM(oi.line_total) DESC
    ) AS store_rank
FROM stores s
JOIN orders o
    ON s.store_id = o.store_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
    AND s.store_id = 'S014'
GROUP BY
    s.store_id,
    s.store_name,
    s.city
ORDER BY store_rank;


WITH store_revenue AS (
    SELECT
        s.store_id,
        s.store_name,
        s.city,
        SUM(oi.line_total) AS total_revenue
    FROM stores s
    JOIN orders o
        ON s.store_id = o.store_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY s.store_id, s.store_name, s.city
),
store_ranking AS (
    SELECT *,
        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS store_rank
    FROM store_revenue
)
SELECT *
FROM store_ranking
WHERE store_id = 'S014';


SELECT
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN order_status = 'Completed' THEN 1
        ELSE 0
    END) AS completed_orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Completed' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM orders;

SELECT
    payment_method,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        (SELECT COUNT(*) FROM orders), 2
    ) AS payment_percentage
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;

SELECT
    YEAR(o.order_date) AS sales_year,
    MONTHNAME(o.order_date) AS sales_month,
    SUM(oi.line_total) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed'
GROUP BY
    YEAR(o.order_date),
    MONTH(o.order_date),
    MONTHNAME(o.order_date)
ORDER BY
    sales_year,
    MONTH(o.order_date)
    
limit 3;


SELECT
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN order_status = 'Cancelled' THEN 1
        ELSE 0
    END) AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS cancellation_rate
FROM orders;
