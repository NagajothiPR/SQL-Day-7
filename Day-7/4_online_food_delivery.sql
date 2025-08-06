CREATE VIEW view_menu_items AS
SELECT item_id, item_name, price FROM menu;

DELIMITER //
CREATE PROCEDURE place_food_order(IN user_id INT, IN item_id INT, IN qty INT)
BEGIN
    INSERT INTO food_orders(user_id) VALUES (user_id);
    SET @order_id = LAST_INSERT_ID();
    INSERT INTO food_items(order_id, item_id, quantity) VALUES (@order_id, item_id, qty);
    UPDATE inventory SET stock = stock - qty WHERE item_id = item_id;
    SELECT 'Order placed. Receipt Generated' AS receipt;
END;
//

CREATE FUNCTION get_delivery_eta(o_id INT)
RETURNS TIME
RETURN (SELECT ETA FROM delivery_queue WHERE order_id = o_id);

CREATE TRIGGER after_order_placed
AFTER INSERT ON food_orders
FOR EACH ROW
INSERT INTO delivery_queue(order_id, status) VALUES (NEW.order_id, 'Queued');

-- Abstraction
GRANT SELECT ON view_menu_items TO customer;
REVOKE SELECT ON menu FROM customer;
