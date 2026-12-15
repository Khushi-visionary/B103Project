USE ecommerce_db;

-- Execute each test individually; errors are expected.

-- Test database constraints


-- Test 1: Duplicate customer email
INSERT INTO customers
(first_name, last_name, email, phone)
VALUES
('Test', 'Customer', 'oliver.thompson@example.com', '+61400000001');

-- Test 2: Invalid category foreign key
INSERT INTO products
(category_id, product_name, description, price, sku, is_active)
VALUES
(999, 'Test Product', 'Invalid category test',
 50.00, 'TEST-INVALID-001', 1);

-- Test 3: Negative product price
INSERT INTO products
(category_id, product_name, description, price, sku, is_active)
VALUES
(1, 'Negative Price Test', 'Constraint validation',
 -50.00, 'TEST-INVALID-002', 1);

-- Test 4: Zero quantity in order items
INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 0, 50.00);


