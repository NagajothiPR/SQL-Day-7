CREATE VIEW view_available_rooms AS
SELECT room_id, room_type, rate FROM rooms WHERE status = 'Available';

DELIMITER //
CREATE PROCEDURE book_room(IN guest_id INT, IN room_id INT, IN from_date DATE, IN to_date DATE)
BEGIN
    START TRANSACTION;
    INSERT INTO bookings(guest_id, room_id, check_in, check_out) VALUES (guest_id, room_id, from_date, to_date);
    UPDATE rooms SET status = 'Booked' WHERE room_id = room_id;
    COMMIT;
END;
//

CREATE FUNCTION calculate_stay_cost(r_id INT, days INT)
RETURNS DECIMAL(10,2)
RETURN (
    SELECT rate * days FROM rooms WHERE room_id = r_id
);

CREATE TRIGGER after_booking
AFTER INSERT ON bookings
FOR EACH ROW
UPDATE rooms SET status = 'Occupied' WHERE room_id = NEW.room_id;

GRANT SELECT ON view_available_rooms TO reception;
REVOKE SELECT ON rooms FROM reception;
