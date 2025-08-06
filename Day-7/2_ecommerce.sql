CREATE VIEW view_order_summary AS
SELECT o.order_id, c.name AS customer_name, SUM(oi.price * oi.qty) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;

DELIMITER //
CREATE PROCEDURE place_order(IN cust_id INT, IN prod_id INT, IN qty INT)
BEGIN
    DECLARE o_id INT;
    INSERT INTO orders(customer_id) VALUES (cust_id);
    SET o_id = LAST_INSERT_ID();
    INSERT INTO order_items(order_id, product_id, qty) VALUES (o_id, prod_id, qty);
    INSERT INTO payments(order_id, amount) VALUES (o_id, qty * (SELECT price FROM products WHERE product_id = prod_id));
END;
//

CREATE FUNCTION get_order_total(o_id INT)
RETURNS DECIMAL(10,2)
RETURN (
    SELECT SUM(qty * price) FROM order_items WHERE order_id = o_id
);

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
INSERT INTO order_audit(order_id, created_at) VALUES (NEW.order_id, NOW());

-- Abstraction
GRANT SELECT ON view_order_summary TO employee;
REVOKE SELECT ON customers FROM employee;
