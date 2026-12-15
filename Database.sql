CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- ============================================================
-- Database Tables Creation

-- ============================================================




-- ============================================================
-- 1. CUSTOMERS
-- Stores the basic information of registered customers.
-- ============================================================

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


-- ============================================================
-- 2. ADDRESSES
-- Stores customer delivery and contact addresses.
-- One customer can have multiple addresses.
-- ============================================================

CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    street VARCHAR(150) NOT NULL,
    city VARCHAR(80) NOT NULL,
    state VARCHAR(80),
    postal_code VARCHAR(15) NOT NULL,
    country VARCHAR(80) NOT NULL,

    CONSTRAINT fk_addresses_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 3. CATEGORIES
-- Maintains product categories separately to avoid
-- repeating category information in the products table.
-- ============================================================

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;


-- ============================================================
-- 4. SUPPLIERS
-- Stores the contact information of product suppliers.
-- ============================================================

CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(120) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20)
) ENGINE=InnoDB;


-- ============================================================
-- 5. PRODUCTS
-- Stores product details and links each product
-- to its corresponding category.
-- ============================================================

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    is_active BOOLEAN DEFAULT TRUE,

    CONSTRAINT chk_products_price
        CHECK (price >= 0),

    CONSTRAINT fk_products_categories
        FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 6. PRODUCT_SUPPLIERS
-- Resolves the many-to-many relationship between
-- products and suppliers.
-- ============================================================

CREATE TABLE product_suppliers (
    product_supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    supplier_id INT NOT NULL,
    supply_price DECIMAL(10,2) NOT NULL,

    CONSTRAINT uq_product_supplier
        UNIQUE (product_id, supplier_id),

    CONSTRAINT chk_supply_price
        CHECK (supply_price >= 0),

    CONSTRAINT fk_product_suppliers_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_product_suppliers_suppliers
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 7. SHOPPING_CARTS
-- Stores shopping carts created by registered customers.
-- ============================================================

CREATE TABLE shopping_carts (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    cart_status VARCHAR(20) NOT NULL DEFAULT 'Active',

    CONSTRAINT chk_cart_status
        CHECK (cart_status IN ('Active', 'Completed', 'Abandoned')),

    CONSTRAINT fk_shopping_carts_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 8. CART_ITEMS
-- Stores the products and quantities added to each cart.
-- The same product cannot appear twice in one cart.
-- ============================================================

CREATE TABLE cart_items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    cart_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,

    CONSTRAINT uq_cart_product
        UNIQUE (cart_id, product_id),

    CONSTRAINT chk_cart_item_quantity
        CHECK (quantity > 0),

    CONSTRAINT fk_cart_items_carts
        FOREIGN KEY (cart_id)
        REFERENCES shopping_carts(cart_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_cart_items_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 9. ORDERS
-- Stores customer order information and the delivery
-- address selected when an order is placed.
-- ============================================================

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(25) NOT NULL DEFAULT 'Pending',

    CONSTRAINT chk_order_status
        CHECK (order_status IN (
            'Pending',
            'Confirmed',
            'Processing',
            'Shipped',
            'Delivered',
            'Cancelled'
        )),

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orders_addresses
        FOREIGN KEY (address_id)
        REFERENCES addresses(address_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 10. ORDER_ITEMS
-- Stores individual products included in each order.
-- Unit price is retained to preserve the original
-- purchase price if the product price changes later.
-- ============================================================

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,

    CONSTRAINT uq_order_product
        UNIQUE (order_id, product_id),

    CONSTRAINT chk_order_item_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_order_item_price
        CHECK (unit_price >= 0),

    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 11. PAYMENTS
-- Records payments received against customer orders.
-- Multiple payment records can be associated with an order.
-- ============================================================

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_payment_amount
        CHECK (amount > 0),

    CONSTRAINT chk_payment_method
        CHECK (payment_method IN (
            'Credit Card',
            'Debit Card',
            'UPI',
            'Net Banking',
            'Cash on Delivery'
        )),

    CONSTRAINT chk_payment_status
        CHECK (payment_status IN (
            'Pending',
            'Completed',
            'Failed',
            'Refunded'
        )),

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 12. REFUNDS
-- Stores refund details linked to the original payment.
-- ============================================================

CREATE TABLE refunds (
    refund_id INT AUTO_INCREMENT PRIMARY KEY,
    payment_id INT NOT NULL,
    refund_amount DECIMAL(10,2) NOT NULL,
    refund_reason VARCHAR(255),
    refund_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_refund_amount
        CHECK (refund_amount > 0),

    CONSTRAINT fk_refunds_payments
        FOREIGN KEY (payment_id)
        REFERENCES payments(payment_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 13. INVENTORY
-- Maintains the available stock quantity and reorder level
-- for each product.
-- ============================================================

CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    quantity_available INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_inventory_quantity
        CHECK (quantity_available >= 0),

    CONSTRAINT chk_inventory_reorder
        CHECK (reorder_level >= 0),

    CONSTRAINT fk_inventory_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 14. SHIPMENTS
-- Stores shipping and delivery information for orders.
-- ============================================================

CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    tracking_number VARCHAR(100) NOT NULL UNIQUE,
    shipping_method VARCHAR(50) NOT NULL,
    shipment_status VARCHAR(25) NOT NULL DEFAULT 'Preparing',
    shipped_date DATETIME,
    delivered_date DATETIME,

    CONSTRAINT chk_shipment_status
        CHECK (shipment_status IN (
            'Preparing',
            'Dispatched',
            'In Transit',
            'Delivered',
            'Returned'
        )),

    CONSTRAINT chk_shipment_dates
        CHECK (
            delivered_date IS NULL
            OR (
                shipped_date IS NOT NULL
                AND delivered_date >= shipped_date
            )
        ),

    CONSTRAINT fk_shipments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;


-- ============================================================
-- 15. REVIEWS
-- Stores product ratings and feedback submitted by customers.
-- A customer can review a particular product only once.
-- ============================================================

CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT NOT NULL,
    review_comment TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_customer_product_review
        UNIQUE (customer_id, product_id),

    CONSTRAINT chk_review_rating
        CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT fk_reviews_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_reviews_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;



-- ====================================

-- Inserting Sample data into tables

-- ======================================


-- ============================================================
-- 1. CUSTOMERS
-- Australian customer names and contact details.
-- ============================================================

INSERT INTO customers
(first_name, last_name, email, phone)
VALUES
('Oliver', 'Thompson', 'oliver.thompson@example.com', '0412345678'),
('Charlotte', 'Williams', 'charlotte.williams@example.com', '0423456789'),
('Jack', 'Anderson', 'jack.anderson@example.com', '0434567890'),
('Amelia', 'Brown', 'amelia.brown@example.com', '0445678901'),
('Noah', 'Wilson', 'noah.wilson@example.com', '0456789012'),
('Isla', 'Taylor', 'isla.taylor@example.com', '0467890123'),
('William', 'Martin', 'william.martin@example.com', '0478901234'),
('Mia', 'Davies', 'mia.davies@example.com', '0489012345'),
('Thomas', 'White', 'thomas.white@example.com', '0490123456'),
('Grace', 'Harris', 'grace.harris@example.com', '0401234567'),
('Liam', 'Clark', 'liam.clark@example.com', '0413456789'),
('Sophie', 'Walker', 'sophie.walker@example.com', '0424567890'),
('Henry', 'Robinson', 'henry.robinson@example.com', '0435678901'),
('Ava', 'Hall', 'ava.hall@example.com', '0446789012'),
('James', 'Young', 'james.young@example.com', '0457890123'),
('Chloe', 'King', 'chloe.king@example.com', '0468901234'),
('Lucas', 'Wright', 'lucas.wright@example.com', '0479012345'),
('Ruby', 'Green', 'ruby.green@example.com', '0480123456'),
('Ethan', 'Baker', 'ethan.baker@example.com', '0491234567'),
('Emily', 'Mitchell', 'emily.mitchell@example.com', '0402345678');


-- ============================================================
-- 2. ADDRESSES
-- Australian residential and delivery addresses.
-- Each address belongs to an existing customer.
-- ============================================================

INSERT INTO addresses
(customer_id, street, city, state, postal_code, country)
VALUES
(1, '25 George Street', 'Sydney', 'NSW', '2000', 'Australia'),
(2, '18 Collins Street', 'Melbourne', 'VIC', '3000', 'Australia'),
(3, '42 Queen Street', 'Brisbane', 'QLD', '4000', 'Australia'),
(4, '15 Hay Street', 'Perth', 'WA', '6000', 'Australia'),
(5, '30 King William Street', 'Adelaide', 'SA', '5000', 'Australia'),
(6, '12 London Circuit', 'Canberra', 'ACT', '2601', 'Australia'),
(7, '55 Hunter Street', 'Newcastle', 'NSW', '2300', 'Australia'),
(8, '21 Bourke Street', 'Melbourne', 'VIC', '3000', 'Australia'),
(9, '33 Adelaide Street', 'Brisbane', 'QLD', '4000', 'Australia'),
(10, '10 Murray Street', 'Hobart', 'TAS', '7000', 'Australia');


-- ============================================================
-- 3. CATEGORIES
-- Product categories used to organise the online catalogue.
-- ============================================================

INSERT INTO categories
(category_name, description)
VALUES
('Electronics', 'Electronic devices and accessories'),
('Clothing', 'Everyday clothing and fashion products'),
('Home and Kitchen', 'Household and kitchen essentials'),
('Books', 'Educational books and general reading'),
('Sports and Fitness', 'Fitness and outdoor equipment'),
('Beauty and Personal Care', 'Personal care and beauty products'),
('Furniture', 'Indoor furniture and home furnishings'),
('Toys and Games', 'Toys, games and entertainment products');


-- ============================================================
-- 4. SUPPLIERS
-- Fictional Australian suppliers and their contact details.
-- ============================================================

INSERT INTO suppliers
(supplier_name, email, phone)
VALUES
('Sydney Tech Supplies', 'sales@sydneytech.example.com', '0291234567'),
('Melbourne Fashion Wholesale', 'orders@melbfashion.example.com', '0392345678'),
('Brisbane Home Essentials', 'sales@brisbanehome.example.com', '0733456789'),
('Perth Sports Distribution', 'contact@perthsports.example.com', '0864567890'),
('Adelaide General Traders', 'info@adelaidegeneral.example.com', '0875678901');


-- ============================================================
-- 5. PRODUCTS
-- Product details with prices in Australian dollars.
-- Each product is assigned to an existing category.
-- ============================================================

INSERT INTO products
(category_id, product_name, description, price, sku, is_active)
VALUES
(1, 'Wireless Headphones', 'Bluetooth over-ear headphones', 129.95, 'ELEC001', TRUE),
(1, 'Smart Watch', 'Fitness and notification smartwatch', 199.00, 'ELEC002', TRUE),
(1, 'Portable Speaker', 'Compact Bluetooth speaker', 79.95, 'ELEC003', TRUE),
(2, 'Cotton T-Shirt', 'Regular-fit cotton T-shirt', 29.95, 'CLOT001', TRUE),
(2, 'Denim Jeans', 'Classic straight-fit denim jeans', 69.95, 'CLOT002', TRUE),
(2, 'Winter Jacket', 'Lightweight winter jacket', 119.00, 'CLOT003', TRUE),
(3, 'Electric Kettle', 'Stainless steel electric kettle', 49.95, 'HOME001', TRUE),
(3, 'Coffee Maker', 'Automatic home coffee maker', 149.00, 'HOME002', TRUE),
(3, 'Cookware Set', 'Non-stick kitchen cookware set', 89.95, 'HOME003', TRUE),
(4, 'Business Management', 'Introduction to business management', 45.00, 'BOOK001', TRUE),
(4, 'Data Analytics Guide', 'Practical guide to data analytics', 59.95, 'BOOK002', TRUE),
(5, 'Yoga Mat', 'Non-slip exercise yoga mat', 35.00, 'SPRT001', TRUE),
(5, 'Dumbbell Set', 'Adjustable home workout dumbbells', 89.00, 'SPRT002', TRUE),
(6, 'Skin Care Kit', 'Daily skin care product set', 54.95, 'BEAU001', TRUE),
(6, 'Hair Dryer', 'Compact professional hair dryer', 74.95, 'BEAU002', TRUE),
(7, 'Office Chair', 'Ergonomic adjustable office chair', 249.00, 'FURN001', TRUE),
(7, 'Study Desk', 'Modern wooden study desk', 189.00, 'FURN002', TRUE),
(8, 'Board Game', 'Family strategy board game', 39.95, 'TOYS001', TRUE),
(8, 'Building Blocks', 'Creative building block set', 49.95, 'TOYS002', TRUE),
(1, 'USB-C Hub', 'Multiport USB-C connectivity hub', 65.00, 'ELEC004', TRUE);


-- ============================================================
-- 6. PRODUCT_SUPPLIERS
-- Connects products with their respective suppliers.
-- This table handles the many-to-many relationship.
-- ============================================================

INSERT INTO product_suppliers
(product_id, supplier_id, supply_price)
VALUES
(1, 1, 85.00),
(2, 1, 135.00),
(3, 1, 48.00),
(4, 2, 15.00),
(5, 2, 38.00),
(6, 2, 70.00),
(7, 3, 25.00),
(8, 3, 95.00),
(9, 3, 55.00),
(12, 4, 18.00),
(13, 4, 52.00),
(20, 5, 39.00);


-- ============================================================
-- 7. SHOPPING_CARTS
-- Creates shopping carts for selected customers.
-- ============================================================

INSERT INTO shopping_carts
(customer_id, created_at, cart_status)
VALUES
(1, '2026-11-01 09:15:00', 'Completed'),
(2, '2026-11-02 10:30:00', 'Completed'),
(3, '2026-11-03 11:45:00', 'Active'),
(4, '2026-11-04 12:20:00', 'Abandoned'),
(5, '2026-11-05 13:10:00', 'Completed'),
(6, '2026-11-06 14:00:00', 'Active'),
(7, '2026-11-07 15:25:00', 'Completed'),
(8, '2026-11-08 16:40:00', 'Abandoned'),
(9, '2026-11-09 17:15:00', 'Active'),
(10, '2026-11-10 18:30:00', 'Completed');


-- ============================================================
-- 8. CART_ITEMS
-- Records products selected by customers in their carts.
-- ============================================================

INSERT INTO cart_items
(cart_id, product_id, quantity)
VALUES
(1, 1, 1),
(1, 4, 2),
(2, 2, 1),
(2, 7, 1),
(3, 3, 2),
(3, 12, 1),
(4, 5, 1),
(5, 8, 1),
(5, 10, 2),
(6, 13, 1),
(7, 16, 1),
(8, 18, 2),
(9, 20, 1),
(9, 11, 1),
(10, 14, 1);


-- ============================================================
-- 9. ORDERS
-- Records customer purchases and their delivery addresses.
-- Address ownership matches the corresponding customer.
-- ============================================================

INSERT INTO orders
(customer_id, address_id, order_date, order_status)
VALUES
(1, 1, '2026-11-11 10:00:00', 'Delivered'),
(2, 2, '2026-11-12 11:15:00', 'Delivered'),
(3, 3, '2026-11-13 12:30:00', 'Shipped'),
(4, 4, '2026-11-14 13:45:00', 'Processing'),
(5, 5, '2026-11-15 14:20:00', 'Delivered'),
(6, 6, '2026-11-16 09:30:00', 'Confirmed'),
(7, 7, '2026-11-17 10:45:00', 'Delivered'),
(8, 8, '2026-11-18 11:50:00', 'Cancelled'),
(9, 9, '2026-11-19 15:10:00', 'Shipped'),
(10, 10, '2026-11-20 16:25:00', 'Delivered'),
(1, 1, '2026-11-21 17:40:00', 'Confirmed'),
(2, 2, '2026-11-22 18:15:00', 'Processing');


-- ============================================================
-- 10. ORDER_ITEMS
-- Stores the products purchased within each order.
-- Unit prices represent the price at the time of purchase.
-- ============================================================

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 129.95),
(1, 4, 2, 29.95),
(2, 2, 1, 199.00),
(2, 7, 1, 49.95),
(3, 3, 2, 79.95),
(3, 12, 1, 35.00),
(4, 5, 1, 69.95),
(4, 6, 1, 119.00),
(5, 8, 1, 149.00),
(5, 10, 2, 45.00),
(6, 13, 1, 89.00),
(6, 14, 1, 54.95),
(7, 16, 1, 249.00),
(7, 17, 1, 189.00),
(8, 18, 2, 39.95),
(9, 20, 2, 65.00),
(9, 11, 1, 59.95),
(10, 14, 1, 54.95),
(11, 1, 1, 129.95),
(12, 15, 1, 74.95);


-- ============================================================
-- 11. PAYMENTS
-- Records payment transactions associated with orders.
-- The payment amounts are in Australian dollars.
-- ============================================================

INSERT INTO payments
(order_id, amount, payment_method, payment_status, payment_date)
VALUES
(1, 189.85, 'Credit Card', 'Completed', '2026-11-11 10:05:00'),
(2, 248.95, 'UPI', 'Completed', '2026-11-12 11:20:00'),
(3, 194.90, 'Debit Card', 'Completed', '2026-11-13 12:35:00'),
(4, 188.95, 'Credit Card', 'Completed', '2026-11-14 13:50:00'),
(5, 239.00, 'Net Banking', 'Completed', '2026-11-15 14:25:00'),
(6, 143.95, 'UPI', 'Completed', '2026-11-16 09:35:00'),
(7, 438.00, 'Credit Card', 'Completed', '2026-11-17 10:50:00'),
(8, 79.90, 'Debit Card', 'Refunded', '2026-11-18 11:55:00'),
(9, 189.95, 'Credit Card', 'Completed', '2026-11-19 15:15:00'),
(10, 54.95, 'Cash on Delivery', 'Pending', '2026-11-20 16:30:00'),
(11, 129.95, 'UPI', 'Completed', '2026-11-21 17:45:00'),
(12, 74.95, 'Credit Card', 'Completed', '2026-11-22 18:20:00');


-- ============================================================
-- 12. REFUNDS
-- Records refund transactions for selected payments.
-- ============================================================

INSERT INTO refunds
(payment_id, refund_amount, refund_reason, refund_date)
VALUES
(8, 79.90, 'Customer cancelled the order', '2026-11-19 09:30:00'),
(3, 35.00, 'Partial refund for a returned item', '2026-11-20 10:15:00'),
(7, 50.00, 'Partial refund following a price adjustment', '2026-11-21 11:00:00');


-- ============================================================
-- 13. INVENTORY
-- Records available stock and reorder levels for products.
-- One inventory record is inserted for each product.
-- ============================================================

INSERT INTO inventory
(product_id, quantity_available, reorder_level)
VALUES
(1, 45, 10),
(2, 30, 8),
(3, 12, 5),
(4, 80, 20),
(5, 35, 10),
(6, 8, 10),
(7, 25, 8),
(8, 18, 5),
(9, 40, 10),
(10, 60, 15),
(11, 22, 8),
(12, 5, 10),
(13, 15, 5),
(14, 32, 10),
(15, 9, 10),
(16, 6, 5),
(17, 14, 5),
(18, 50, 12),
(19, 28, 8),
(20, 3, 10);


-- ============================================================
-- 14. SHIPMENTS
-- Records delivery and tracking details for customer orders.
-- Only orders with a shipment record are included here.
-- ============================================================

INSERT INTO shipments
(order_id, tracking_number, shipping_method, shipment_status,
 shipped_date, delivered_date)
VALUES
(1, 'AUS-TRK-1001', 'Standard Delivery', 'Delivered',
 '2026-11-12 09:00:00', '2026-11-15 14:30:00'),

(2, 'AUS-TRK-1002', 'Express Delivery', 'Delivered',
 '2026-11-13 10:00:00', '2026-11-14 16:00:00'),

(3, 'AUS-TRK-1003', 'Standard Delivery', 'In Transit',
 '2026-11-14 11:00:00', NULL),

(5, 'AUS-TRK-1005', 'Standard Delivery', 'Delivered',
 '2026-11-16 09:30:00', '2026-11-19 13:45:00'),

(7, 'AUS-TRK-1007', 'Express Delivery', 'Delivered',
 '2026-11-18 08:30:00', '2026-11-19 15:00:00'),

(9, 'AUS-TRK-1009', 'Standard Delivery', 'In Transit',
 '2026-11-20 12:00:00', NULL),

(10, 'AUS-TRK-1010', 'Standard Delivery', 'Delivered',
 '2026-11-21 09:00:00', '2026-11-24 14:00:00'),

(4, 'AUS-TRK-1004', 'Standard Delivery', 'Preparing',
 NULL, NULL),

(6, 'AUS-TRK-1006', 'Express Delivery', 'Preparing',
 NULL, NULL),

(12, 'AUS-TRK-1012', 'Standard Delivery', 'Preparing',
 NULL, NULL);


-- ============================================================
-- 15. REVIEWS
-- Stores customer ratings and product feedback.
-- Each customer reviews a particular product only once.
-- ============================================================

INSERT INTO reviews
(customer_id, product_id, rating, review_comment, review_date)
VALUES
(1, 1, 5, 'Excellent sound quality and comfortable to wear.', '2026-11-16 10:00:00'),
(2, 2, 4, 'Useful smartwatch with a good battery life.', '2026-11-17 11:30:00'),
(3, 3, 5, 'Great speaker for everyday use.', '2026-11-18 12:15:00'),
(4, 5, 4, 'Good fit and comfortable material.', '2026-11-19 13:00:00'),
(5, 8, 5, 'Makes excellent coffee and is easy to operate.', '2026-11-20 14:45:00'),
(6, 13, 4, 'Good quality equipment for home workouts.', '2026-11-21 09:20:00'),
(7, 16, 5, 'Very comfortable for working long hours.', '2026-11-22 10:40:00'),
(8, 18, 3, 'Enjoyable game but the instructions could be clearer.', '2026-11-23 11:10:00'),
(9, 20, 4, 'Convenient USB hub with useful connections.', '2026-11-24 15:30:00'),
(10, 14, 5, 'Good skincare products and packaging.', '2026-11-25 16:00:00'),
(11, 4, 4, 'Comfortable T-shirt with good fabric quality.', '2026-11-26 17:20:00'),
(12, 15, 5, 'Works well and dries hair quickly.', '2026-11-27 18:10:00');



-- Verify the inserted data

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'addresses', COUNT(*) FROM addresses
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'product_suppliers', COUNT(*) FROM product_suppliers
UNION ALL
SELECT 'shopping_carts', COUNT(*) FROM shopping_carts
UNION ALL
SELECT 'cart_items', COUNT(*) FROM cart_items
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'refunds', COUNT(*) FROM refunds
UNION ALL
SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL
SELECT 'shipments', COUNT(*) FROM shipments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;



-- =========CRUD operations Implementation===============

-- Add a customer

INSERT INTO customers
(first_name, last_name, email, phone)
VALUES
('peter', 'Thompson', 'peter.thompson@example.com',
 '+61412345678');

-- Display available products

SELECT product_id, product_name, price, sku
FROM products
WHERE is_active = 1
ORDER BY price DESC;

-- Change a product price

UPDATE products
SET price = 899.99
WHERE product_id = 1;

-- Remove an abandoned cart

DELETE FROM shopping_carts
WHERE cart_id = 4
AND cart_status = 'Abandoned';

-- ===========================Advanced SQL queries=========================

--Query 1: Products with their categories

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price
FROM products p
INNER JOIN categories c
    ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_name;

-- Query 2: Total revenue by order

SELECT
    o.order_id,
    o.order_date,
    c.first_name,
    c.last_name,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.order_date,
    c.first_name,
    c.last_name
ORDER BY order_total DESC;

-- Query 3: Identify low-stock products


SELECT
    p.product_name,
    i.quantity_available,
    i.reorder_level
FROM inventory i
INNER JOIN products p
    ON i.product_id = p.product_id
WHERE i.quantity_available <= i.reorder_level
ORDER BY i.quantity_available ASC;


-- ==================Database optimisation and indexing=====================

-- Create indexes for frequently accessed columns

-- Index 1: Improve product searches by category
CREATE INDEX idx_products_category
ON products(category_id);

-- Index 2: Improve customer order history searches
CREATE INDEX idx_orders_customer_date
ON orders(customer_id, order_date);

-- Index 3: Improve payment status filtering
CREATE INDEX idx_payments_status
ON payments(payment_status);


-- Analyse query execution using EXPLAIN

-- Analyse product retrieval by category
EXPLAIN
SELECT
    product_id,
    product_name,
    price
FROM products
WHERE category_id = 1;

-- Analyse customer order history
EXPLAIN
SELECT
    order_id,
    order_date,
    order_status
FROM orders
WHERE customer_id = 1
ORDER BY order_date DESC;


-- Display indexes created on database tables

SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    NON_UNIQUE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'ecommerce_db'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- ===================Database Testing and Validation======================

-- Run intentional negative tests separately using Constraint_Tests.sql.

-- Validate relationships and missing records

-- Check orders without order items
SELECT
    o.order_id,
    o.order_status
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_item_id IS NULL;

-- Check products without inventory records
SELECT
    p.product_id,
    p.product_name
FROM products p
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.inventory_id IS NULL;

-- Check orders with addresses belonging to another customer
SELECT
    o.order_id,
    o.customer_id AS order_customer,
    a.customer_id AS address_customer
FROM orders o
INNER JOIN addresses a
    ON o.address_id = a.address_id
WHERE o.customer_id <> a.customer_id;


-- Validate business rules


-- Identify products requiring replenishment
SELECT p.product_name, i.quantity_available, i.reorder_level
FROM inventory i
INNER JOIN products p ON i.product_id = p.product_id
WHERE i.quantity_available <= i.reorder_level
ORDER BY i.quantity_available ASC;

-- Identify orders with excessive completed or refunded payments
SELECT p.order_id, SUM(p.amount) AS total_paid, ot.order_total
FROM payments p
INNER JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items GROUP BY order_id
) ot ON p.order_id = ot.order_id
WHERE p.payment_status IN ('Completed', 'Refunded')
GROUP BY p.order_id, ot.order_total
HAVING SUM(p.amount) > ot.order_total;

-- Identify cumulative refunds exceeding original payments
SELECT p.payment_id, p.amount AS original_payment,
       SUM(r.refund_amount) AS total_refunded
FROM payments p
INNER JOIN refunds r ON p.payment_id = r.payment_id
GROUP BY p.payment_id, p.amount
HAVING SUM(r.refund_amount) > p.amount;
