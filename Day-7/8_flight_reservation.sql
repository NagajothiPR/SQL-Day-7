CREATE VIEW view_flight_schedule AS
SELECT flight_id, departure, arrival, flight_date FROM flights;

DELIMITER //
CREATE PROCEDURE book_flight(IN pass_id INT, IN flight_id INT)
BEGIN
    INSERT INTO bookings(passenger_id, flight_id) VALUES (pass_id, flight_id);
    SELECT CONCAT('PNR-', LAST_INSERT_ID()) AS PNR;
END;
//

CREATE FUNCTION get_passenger_count(f_id INT)
RETURNS INT
RETURN (SELECT COUNT(*) FROM bookings WHERE flight_id = f_id);

CREATE TRIGGER after_checkin
AFTER UPDATE ON bookings
FOR EACH ROW
IF NEW.checked_in = 1 THEN
    UPDATE passengers SET status = 'Boarded' WHERE passenger_id = NEW.passenger_id;
END IF;

-- Abstracted view
GRANT SELECT ON view_flight_schedule TO customers;
REVOKE SELECT ON flights FROM customers;
