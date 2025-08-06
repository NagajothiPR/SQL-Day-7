CREATE VIEW view_now_showing AS
SELECT movie_id, title, show_time FROM shows WHERE is_active = 1;

DELIMITER //
CREATE PROCEDURE book_ticket(IN user_id INT, IN show_id INT, IN seat_no INT)
BEGIN
    INSERT INTO tickets(user_id, show_id, seat_no) VALUES (user_id, show_id, seat_no);
    UPDATE seats SET status = 'Booked' WHERE show_id = show_id AND seat_no = seat_no;
END;
//

CREATE FUNCTION get_available_seats(s_id INT)
RETURNS INT
RETURN (SELECT COUNT(*) FROM seats WHERE show_id = s_id AND status = 'Available');

CREATE TRIGGER before_booking
BEFORE INSERT ON tickets
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM seats WHERE show_id = NEW.show_id AND status = 'Available') = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Houseful';
    END IF;
END;

-- Abstracted access
GRANT SELECT ON view_now_showing TO public;
REVOKE SELECT ON shows FROM public;
