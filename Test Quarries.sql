INSERT INTO departments (department_name)
VALUES ('ICT')
ON CONFLICT (department_name) DO NOTHING;

INSERT INTO programs (department_id, program_name)
SELECT department_id, 'BSc IT'
FROM departments
WHERE department_name = 'ICT'
ON CONFLICT (program_name) DO NOTHING;

INSERT INTO users (email, full_name, role, password_hash)
VALUES ('test.user@example.com', 'Test User', 'Student', 'hash123')
ON CONFLICT (email) DO NOTHING;

INSERT INTO students (student_id, full_name, department_id, program_id, student_class, enrollment_year)
SELECT 'GRP001', 'Test Student', d.department_id, p.program_id, 'ClassA', 2026
FROM departments d
JOIN programs p ON p.department_id = d.department_id
WHERE d.department_name = 'ICT' AND p.program_name = 'BSc IT'
ON CONFLICT (student_id) DO NOTHING;

INSERT INTO modules (program_id, course_name)
SELECT program_id, 'DCOMP 114'
FROM programs
WHERE program_name = 'BSc IT'
ON CONFLICT (course_name) DO NOTHING;

INSERT INTO module_results (student_id, module_id, term, score, grade)
SELECT 'GRP001', module_id, 'Semester 1', 75.50, 'A'
FROM modules
WHERE course_name = 'DCOMP 114'
ON CONFLICT (student_id, module_id, term) DO NOTHING;

INSERT INTO grade_queries (student_id, module_id, reason, status)
SELECT 'GRP001', module_id, 'Check score', 'Pending'
FROM modules
WHERE course_name = 'DCOMP 114';

INSERT INTO audit_logs (actor_email, action, details)
VALUES ('test.user@example.com', 'TEST', 'Inserted test data');

SELECT *
FROM vw_student_transcripts;

BEGIN;
INSERT INTO students (student_id, full_name)
VALUES ('BAD1', 'Peter Chech');
ROLLBACK;

ROLLBACK;