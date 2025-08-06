CREATE VIEW view_patient_summary AS
SELECT p.name, p.age, a.appointment_date
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_date = (
    SELECT MAX(appointment_date) FROM appointments WHERE patient_id = p.patient_id
);

DELIMITER //
CREATE PROCEDURE add_patient_visit(IN p_id INT, IN doc_id INT, IN visit_date DATE)
BEGIN
    INSERT INTO appointments(patient_id, doctor_id, appointment_date) VALUES (p_id, doc_id, visit_date);
    INSERT INTO visit_log(patient_id, visit_date) VALUES (p_id, visit_date);
END;
//

CREATE FUNCTION get_doctor_schedule(d_id INT)
RETURNS TABLE
RETURN (SELECT * FROM appointments WHERE doctor_id = d_id ORDER BY appointment_date);

CREATE TRIGGER after_insert_appointment
AFTER INSERT ON appointments
FOR EACH ROW
UPDATE doctors SET availability = 'No' WHERE doctor_id = NEW.doctor_id;

-- Abstraction
GRANT SELECT ON view_patient_summary TO non_admin;
REVOKE SELECT ON patients FROM non_admin;
