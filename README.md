ACADEX DATABASE (acadex_portal_db) 
DIT 1101
GROUP 4
JOSEPH LAWRENCE KROMANSON
JOSHUA MUSTAPHA BUNDUKA
SAMUEL VICTOR AMARA
RUTH JOHN
CORDELIA WYSE

1. Project Overview & System Context
The acadex_portal_db PostgreSQL database serves as the relational backend for Acadex (Exam_Result.app), a desktop exam and academic results management system developed alongside the Object-Oriented Programming 1 (OOP 1) PyQt6 application. The database centralizes academic records—including organizational units, user accounts, student profiles, academic modules, module results, student grade queries, and administrative audit logs—so institutional data is stored consistently, validated reliably, and retrieved efficiently.
In integration with the OOP 1 desktop application, Python backend modules (such as manager.py and auth_service.py using psycopg2) interact with acadex_portal_db to authenticate users, register students, enter and update scores, render student transcripts and analytics, and manage grade review requests. By placing data integrity constraints, automatic grading/timestamp triggers, and transcript view logic inside PostgreSQL, the database protects accuracy across all operations.

2. UN Sustainable Development Goals (SDG) & Digital Public Goods (DPG) Alignment
•	UN SDG 4 (Quality Education): Supports transparent, accurate, and organized tracking of student enrollment, course performance, grades, and transcripts, helping academic departments and learners monitor progress and resolve grade queries fairly.
•	UN SDG 16 (Peace, Justice and Strong Institutions): Promotes institutional accountability, data integrity, and traceability through relational constraints, role definitions, transaction rollbacks, and audit_logs tracking system and grading actions.
•	UN SDG 9 (Industry, Innovation and Infrastructure): Demonstrates structured, standards-compliant relational database design and modular backend integration using open-source PostgreSQL and Python tooling.
•	Digital Public Goods (DPG) Principles: Built with open-source components (PostgreSQL and Python) and structured around clean schemas, documented setup steps, and auditable records that support reusable, transparent educational record-keeping practices without proprietary lock-in.

3. Database Schema, Tables & Integrity Constraints
The database schema is normalized to Third Normal Form (3NF) across eight tables in the public schema, separating departments, programs, users, students, modules, module results, grade queries, and audit logs to eliminate redundant data and maintain referential integrity.
Table Name	Key Columns & Relationships	Constraints & Purpose
departments	department_id (PK), department_name, created_at	UNIQUE department_name; non-empty name CHECK; stores academic departments.
programs	program_id (PK), department_id (FK -> departments), program_name, created_at	RESTRICT on delete, CASCADE on update; UNIQUE program_name; non-empty CHECK.
users	email (PK), full_name, role, password_hash, created_at	Email regex CHECK; role restricted to 'Student' or 'Lecturer'; non-empty name/hash CHECKs.
students	student_id (PK), full_name, department_id (FK), program_id (FK), student_class, enrollment_year, created_at, updated_at	ID format CHECK (^GRP[0-9]+$); enrollment_year 2000-2099 CHECK; non-empty name CHECK.
modules	module_id (PK), program_id (FK -> programs, ON DELETE SET NULL), course_name, created_at	UNIQUE course_name; non-empty course name CHECK; links courses to programs.
module_results	result_id (PK), student_id (FK -> students, CASCADE), module_id (FK -> modules, RESTRICT), term, score, grade, created_at, updated_at	Score 0.00-100.00 CHECK; non-empty term CHECK; valid grade CHECK; UNIQUE (student_id, module_id, term).
grade_queries	query_id (PK), student_id (FK -> students, CASCADE), module_id (FK -> modules, SET NULL), reason, status, created_at	Non-empty reason CHECK; status restricted to 'Pending', 'Reviewed', or 'Resolved'.
audit_logs	log_id (PK), actor_email, action, details, created_at	Records actor email, action type, action details, and timestamp for operational traceability.

4. Database Operations, Automation, View, Indexes & Transactions
•	Grading Function (fn_compute_letter_grade): A PL/pgSQL immutable function that maps numeric scores to letter grades across the grading scale (80+ -> A+, 75+ -> A, 70+ -> B+, 65+ -> B, 60+ -> C+, 55+ -> C, 50+ -> D, below 50 -> F).
•	Result Synchronization Trigger (trg_module_results_sync): Fires BEFORE INSERT OR UPDATE on module_results via trg_fn_module_results_sync to round numeric scores to two decimal places, compute and assign the letter grade automatically, and update updated_at on row updates.
•	Student Timestamp Trigger (trg_students_updated_at): Fires BEFORE UPDATE on students via trg_fn_students_updated_at so updated_at reflects the latest modification timestamp whenever a student record is updated.
•	Transcript View (vw_student_transcripts): Joins students, departments, programs, module_results, and modules to present unified transcript records along with grade points (4.00 for A+/A, 3.50 for B+, 3.00 for B, 2.50 for C+, 2.00 for C, 1.00 for D, and 0.00 for F).
•	Indexes for Query Performance: Creates six indexes (idx_students_department_id, idx_students_program_id, idx_module_results_student_id, idx_module_results_module_id, idx_grade_queries_student_id, and idx_audit_logs_created_at DESC) to accelerate foreign-key joins, student lookups, and recent audit log retrieval.
•	Transaction & Rollback Operations: Supports atomic multi-statement execution using BEGIN, COMMIT, and ROLLBACK so valid schema/data batches commit together and invalid operations or constraint violations can be rolled back cleanly without leaving partial state.


