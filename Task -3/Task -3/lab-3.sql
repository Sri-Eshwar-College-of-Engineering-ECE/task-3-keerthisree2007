-- =========================================
-- CLEAN START (IMPORTANT)
-- =========================================
DROP TABLE IF EXISTS payments, order_items, orders, inventory, products, users;

-- =========================================
-- USERS TABLE
-- =========================================
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================
-- PRODUCTS TABLE (JSONB)
-- =========================================
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    attributes JSONB
);

-- =========================================
-- INVENTORY TABLE
-- =========================================
CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    stock INT CHECK (stock >= 0),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================================
-- ORDERS TABLE
-- =========================================
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    user_id INT,
    total_amount DECIMAL(10,2),
    status VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- =========================================
-- ORDER ITEMS
-- =========================================
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================================
-- PAYMENTS TABLE
-- =========================================
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT,
    amount DECIMAL(10,2),
    status VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- =========================================
-- INDEXES (PERFORMANCE)
-- =========================================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);

-- JSONB INDEX
CREATE INDEX idx_products_json ON products USING GIN (attributes);

-- =========================================
-- INSERT USERS
-- =========================================
INSERT INTO users (name, email) VALUES
('Ammu', 'ammu@gmail.com'),
('John', 'john@gmail.com'),
('riya', 'riya@gmail.com'),
('Kumar', 'kumar@gmail.com');

-- =========================================
-- INSERT PRODUCTS
-- =========================================
INSERT INTO products (name, price, attributes) VALUES
('T-Shirt', 500, '{"brand":"Nike","color":"black","size":"M"}'),
('Shoes', 2000, '{"brand":"Adidas","color":"white","size":"9"}'),
('Watch', 1500, '{"brand":"Fastrack","color":"blue"}'),
('Bag', 800, '{"brand":"Puma","color":"red"}');

-- =========================================
-- INVENTORY
-- =========================================
INSERT INTO inventory VALUES
(1, 100),
(2, 50),
(3, 30),
(4, 20);

-- =========================================
-- TRANSACTION (MULTIPLE ORDERS)
-- =========================================
BEGIN;

-- Order 1
INSERT INTO orders (user_id, total_amount, status)
VALUES (1, 1000, 'placed');

INSERT INTO order_items (order_id, product_id, quantity, price)
VALUES (1, 1, 2, 500);

UPDATE inventory SET stock = stock - 2 WHERE product_id = 1;

INSERT INTO payments (order_id, amount, status)
VALUES (1, 1000, 'paid');

-- Order 2
INSERT INTO orders (user_id, total_amount, status)
VALUES (2, 2000, 'placed');

INSERT INTO order_items (order_id, product_id, quantity, price)
VALUES (2, 2, 1, 2000);

UPDATE inventory SET stock = stock - 1 WHERE product_id = 2;

INSERT INTO payments (order_id, amount, status)
VALUES (2, 2000, 'paid');

COMMIT;

-- =========================================
-- VIEW TABLE DATA (IMPORTANT)
-- =========================================

-- USERS TABLE
SELECT * FROM users;

-- PRODUCTS TABLE
SELECT * FROM products;

-- INVENTORY TABLE
SELECT * FROM inventory;

-- ORDERS TABLE
SELECT * FROM orders;

-- ORDER ITEMS
SELECT * FROM order_items;

-- PAYMENTS
SELECT * FROM payments;

-- =========================================
-- JOIN QUERY (FULL DETAILS)
-- =========================================
SELECT 
u.name AS customer,
o.order_id,
p.name AS product,
oi.quantity,
o.total_amount
FROM users u
JOIN orders o ON u.user_id = o.user_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id;

-- =========================================
-- JSON QUERY
-- =========================================
SELECT name, attributes->>'brand' AS brand
FROM products;

-- =========================================
-- TOP SELLING PRODUCTS
-- =========================================
SELECT product_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY product_id
ORDER BY total_sold DESC;

SELECT * FROM users;
SELECT * FROM products;

