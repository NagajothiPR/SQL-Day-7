CREATE VIEW view_attendance_summary AS
SELECT m.name, s.session_date, s.trainer_id
FROM members m
JOIN sessions s ON m.member_id = s.member_id;

DELIMITER //
CREATE PROCEDURE log_attendance(IN m_id INT, IN s_id INT)
BEGIN
    INSERT INTO attendance(member_id, session_id, attendance_date) VALUES (m_id, s_id, CURDATE());
END;
//

CREATE FUNCTION get_monthly_visits(m_id INT)
RETURNS INT
RETURN (
    SELECT COUNT(*) FROM attendance
    WHERE member_id = m_id AND MONTH(attendance_date) = MONTH(CURDATE())
);

CREATE TRIGGER after_attendance
AFTER INSERT ON attendance
FOR EACH ROW
UPDATE members SET points = points + 10 WHERE member_id = NEW.member_id;

CREATE VIEW view_active_members AS
SELECT name FROM members WHERE active = 1;
