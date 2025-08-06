CREATE VIEW view_student_grades AS
SELECT s.student_id, s.name, c.course_name, e.marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id;

DELIMITER //
CREATE PROCEDURE update_grade(IN s_id INT, IN c_id INT, IN new_mark INT)
BEGIN
    UPDATE enrollments SET marks = new_mark WHERE student_id = s_id AND course_id = c_id;
    INSERT INTO grade_audit(student_id, course_id, new_mark, updated_at) VALUES (s_id, c_id, new_mark, NOW());
END;
//

CREATE FUNCTION calculate_gpa(s_id INT)
RETURNS DECIMAL(4,2)
RETURN (
    SELECT AVG(marks)/20 FROM enrollments WHERE student_id = s_id
);

CREATE TRIGGER before_update_grades
BEFORE UPDATE ON enrollments
FOR EACH ROW
BEGIN
    IF (SELECT is_locked FROM courses WHERE course_id = NEW.course_id) = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grades are locked';
    END IF;
END;

CREATE VIEW view_final_results AS
SELECT student_id, AVG(marks) AS final_mark FROM enrollments GROUP BY student_id;
