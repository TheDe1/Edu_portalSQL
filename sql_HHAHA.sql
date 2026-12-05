DROP DATABASE IF EXISTS edu_portal;
CREATE DATABASE edu_portal
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE edu_portal;

CREATE TABLE roles (
    role_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    role_name    VARCHAR(30)  NOT NULL,
    description  VARCHAR(255) NULL,
    PRIMARY KEY (role_id),
    UNIQUE KEY uq_roles_name (role_name)
) ENGINE=InnoDB;

CREATE TABLE users (
    user_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
    role_id        INT UNSIGNED NOT NULL,
    username       VARCHAR(50)  NOT NULL,
    email          VARCHAR(120) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    status         ENUM('active','inactive','suspended') NOT NULL DEFAULT 'active',
    last_login_at  DATETIME NULL,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email),
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles (role_id)
) ENGINE=InnoDB;

CREATE TABLE password_resets (
    reset_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id     INT UNSIGNED NOT NULL,
    token_hash  VARCHAR(255) NOT NULL,
    expires_at  DATETIME NOT NULL,
    used_at     DATETIME NULL,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (reset_id),
    KEY idx_pwreset_user (user_id),
    CONSTRAINT fk_pwreset_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE departments (
    department_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    dept_code        VARCHAR(20)  NOT NULL,
    dept_name        VARCHAR(120) NOT NULL,
    head_teacher_id  INT UNSIGNED NULL,
    PRIMARY KEY (department_id),
    UNIQUE KEY uq_dept_code (dept_code),
    UNIQUE KEY uq_dept_name (dept_name)
) ENGINE=InnoDB;

CREATE TABLE programs (
    program_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    department_id   INT UNSIGNED NOT NULL,
    program_code    VARCHAR(20)  NOT NULL,
    program_name    VARCHAR(150) NOT NULL,
    degree_level    ENUM('certificate','diploma','bachelor','master','doctorate') NOT NULL DEFAULT 'bachelor',
    duration_years  TINYINT UNSIGNED NOT NULL DEFAULT 4,
    total_units     SMALLINT UNSIGNED NULL,
    is_active       TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (program_id),
    UNIQUE KEY uq_program_code (program_code),
    CONSTRAINT fk_programs_dept FOREIGN KEY (department_id) REFERENCES departments (department_id)
) ENGINE=InnoDB;

CREATE TABLE academic_years (
    academic_year_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    year_label        VARCHAR(20) NOT NULL,
    start_date        DATE NOT NULL,
    end_date          DATE NOT NULL,
    is_current        TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (academic_year_id),
    UNIQUE KEY uq_year_label (year_label),
    CONSTRAINT chk_ay_dates CHECK (start_date < end_date)
) ENGINE=InnoDB;

CREATE TABLE terms (
    term_id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    academic_year_id  INT UNSIGNED NOT NULL,
    term_name         VARCHAR(30) NOT NULL,
    start_date        DATE NOT NULL,
    end_date          DATE NOT NULL,
    enrollment_start  DATE NULL,
    enrollment_end    DATE NULL,
    is_current        TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (term_id),
    UNIQUE KEY uq_term (academic_year_id, term_name),
    CONSTRAINT fk_terms_ay FOREIGN KEY (academic_year_id) REFERENCES academic_years (academic_year_id),
    CONSTRAINT chk_term_dates CHECK (start_date < end_date)
) ENGINE=InnoDB;

CREATE TABLE subjects (
    subject_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    department_id  INT UNSIGNED NOT NULL,
    subject_code   VARCHAR(20)  NOT NULL,
    subject_name   VARCHAR(150) NOT NULL,
    description    TEXT NULL,
    units          DECIMAL(3,1) NOT NULL DEFAULT 3.0,
    lecture_hours  TINYINT UNSIGNED NOT NULL DEFAULT 3,
    lab_hours      TINYINT UNSIGNED NOT NULL DEFAULT 0,
    is_active      TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (subject_id),
    UNIQUE KEY uq_subject_code (subject_code),
    CONSTRAINT fk_subjects_dept FOREIGN KEY (department_id) REFERENCES departments (department_id)
) ENGINE=InnoDB;

CREATE TABLE program_subjects (
    program_id  INT UNSIGNED NOT NULL,
    subject_id  INT UNSIGNED NOT NULL,
    year_level  TINYINT UNSIGNED NOT NULL,
    term_no     TINYINT UNSIGNED NOT NULL DEFAULT 1,
    is_required TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (program_id, subject_id),
    CONSTRAINT fk_ps_program FOREIGN KEY (program_id) REFERENCES programs (program_id) ON DELETE CASCADE,
    CONSTRAINT fk_ps_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE subject_prerequisites (
    subject_id       INT UNSIGNED NOT NULL,
    prerequisite_id  INT UNSIGNED NOT NULL,
    PRIMARY KEY (subject_id, prerequisite_id),
    CONSTRAINT fk_prereq_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id) ON DELETE CASCADE,
    CONSTRAINT fk_prereq_prereq  FOREIGN KEY (prerequisite_id) REFERENCES subjects (subject_id) ON DELETE CASCADE,
    CONSTRAINT chk_prereq_self CHECK (subject_id <> prerequisite_id)
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    room_code  VARCHAR(20) NOT NULL,
    building   VARCHAR(60) NULL,
    capacity   SMALLINT UNSIGNED NOT NULL DEFAULT 40,
    room_type  ENUM('lecture','laboratory','auditorium','online') NOT NULL DEFAULT 'lecture',
    PRIMARY KEY (room_id),
    UNIQUE KEY uq_room_code (room_code)
) ENGINE=InnoDB;

CREATE TABLE teachers (
    teacher_id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id            INT UNSIGNED NOT NULL,
    department_id      INT UNSIGNED NOT NULL,
    employee_no        VARCHAR(30) NOT NULL,
    first_name         VARCHAR(60) NOT NULL,
    middle_name        VARCHAR(60) NULL,
    last_name          VARCHAR(60) NOT NULL,
    gender             ENUM('male','female','other') NULL,
    birth_date         DATE NULL,
    phone              VARCHAR(25) NULL,
    address            VARCHAR(255) NULL,
    hire_date          DATE NULL,
    employment_status  ENUM('full_time','part_time','contractual','retired') NOT NULL DEFAULT 'full_time',
    PRIMARY KEY (teacher_id),
    UNIQUE KEY uq_teacher_user (user_id),
    UNIQUE KEY uq_teacher_empno (employee_no),
    CONSTRAINT fk_teachers_user FOREIGN KEY (user_id) REFERENCES users (user_id),
    CONSTRAINT fk_teachers_dept FOREIGN KEY (department_id) REFERENCES departments (department_id)
) ENGINE=InnoDB;

CREATE TABLE students (
    student_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id         INT UNSIGNED NOT NULL,
    program_id      INT UNSIGNED NOT NULL,
    student_no      VARCHAR(30) NOT NULL,
    first_name      VARCHAR(60) NOT NULL,
    middle_name     VARCHAR(60) NULL,
    last_name       VARCHAR(60) NOT NULL,
    gender          ENUM('male','female','other') NULL,
    birth_date      DATE NULL,
    phone           VARCHAR(25) NULL,
    address         VARCHAR(255) NULL,
    year_level      TINYINT UNSIGNED NOT NULL DEFAULT 1,
    admission_date  DATE NULL,
    status          ENUM('active','on_leave','dropped','graduated','transferred') NOT NULL DEFAULT 'active',
    PRIMARY KEY (student_id),
    UNIQUE KEY uq_student_user (user_id),
    UNIQUE KEY uq_student_no (student_no),
    KEY idx_students_program (program_id),
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users (user_id),
    CONSTRAINT fk_students_program FOREIGN KEY (program_id) REFERENCES programs (program_id)
) ENGINE=InnoDB;

CREATE TABLE guardians (
    guardian_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id      INT UNSIGNED NULL,
    first_name   VARCHAR(60) NOT NULL,
    last_name    VARCHAR(60) NOT NULL,
    phone        VARCHAR(25) NULL,
    email        VARCHAR(120) NULL,
    address      VARCHAR(255) NULL,
    occupation   VARCHAR(100) NULL,
    PRIMARY KEY (guardian_id),
    UNIQUE KEY uq_guardian_user (user_id),
    CONSTRAINT fk_guardians_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE student_guardians (
    student_id          INT UNSIGNED NOT NULL,
    guardian_id         INT UNSIGNED NOT NULL,
    relationship        VARCHAR(40) NOT NULL,
    is_primary_contact  TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (student_id, guardian_id),
    CONSTRAINT fk_sg_student  FOREIGN KEY (student_id)  REFERENCES students (student_id) ON DELETE CASCADE,
    CONSTRAINT fk_sg_guardian FOREIGN KEY (guardian_id) REFERENCES guardians (guardian_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE staff (
    staff_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id        INT UNSIGNED NOT NULL,
    department_id  INT UNSIGNED NULL,
    employee_no    VARCHAR(30) NOT NULL,
    first_name     VARCHAR(60) NOT NULL,
    last_name      VARCHAR(60) NOT NULL,
    position       VARCHAR(80) NULL,
    phone          VARCHAR(25) NULL,
    PRIMARY KEY (staff_id),
    UNIQUE KEY uq_staff_user (user_id),
    UNIQUE KEY uq_staff_empno (employee_no),
    CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES users (user_id),
    CONSTRAINT fk_staff_dept FOREIGN KEY (department_id) REFERENCES departments (department_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE sections (
    section_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    subject_id    INT UNSIGNED NOT NULL,
    term_id       INT UNSIGNED NOT NULL,
    teacher_id    INT UNSIGNED NULL,
    section_code  VARCHAR(20) NOT NULL,
    capacity      SMALLINT UNSIGNED NOT NULL DEFAULT 40,
    status        ENUM('open','closed','cancelled') NOT NULL DEFAULT 'open',
    PRIMARY KEY (section_id),
    UNIQUE KEY uq_section (subject_id, term_id, section_code),
    KEY idx_sections_teacher (teacher_id),
    KEY idx_sections_term (term_id),
    CONSTRAINT fk_sections_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id),
    CONSTRAINT fk_sections_term    FOREIGN KEY (term_id)    REFERENCES terms (term_id),
    CONSTRAINT fk_sections_teacher FOREIGN KEY (teacher_id) REFERENCES teachers (teacher_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE section_schedules (
    schedule_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    section_id   INT UNSIGNED NOT NULL,
    room_id      INT UNSIGNED NULL,
    day_of_week  ENUM('Mon','Tue','Wed','Thu','Fri','Sat','Sun') NOT NULL,
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    PRIMARY KEY (schedule_id),
    UNIQUE KEY uq_room_slot (room_id, day_of_week, start_time),
    KEY idx_sched_section (section_id),
    CONSTRAINT fk_sched_section FOREIGN KEY (section_id) REFERENCES sections (section_id) ON DELETE CASCADE,
    CONSTRAINT fk_sched_room    FOREIGN KEY (room_id)    REFERENCES rooms (room_id) ON DELETE SET NULL,
    CONSTRAINT chk_sched_time CHECK (start_time < end_time)
) ENGINE=InnoDB;

CREATE TABLE registrations (
    registration_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id       INT UNSIGNED NOT NULL,
    term_id          INT UNSIGNED NOT NULL,
    program_id       INT UNSIGNED NOT NULL,
    year_level       TINYINT UNSIGNED NOT NULL,
    status           ENUM('pending','enrolled','cancelled') NOT NULL DEFAULT 'pending',
    registered_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (registration_id),
    UNIQUE KEY uq_registration (student_id, term_id),
    CONSTRAINT fk_reg_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT fk_reg_term    FOREIGN KEY (term_id)    REFERENCES terms (term_id),
    CONSTRAINT fk_reg_program FOREIGN KEY (program_id) REFERENCES programs (program_id)
) ENGINE=InnoDB;

CREATE TABLE enrollments (
    enrollment_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id     INT UNSIGNED NOT NULL,
    section_id     INT UNSIGNED NOT NULL,
    enrolled_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status         ENUM('enrolled','dropped','withdrawn','completed','failed','incomplete') NOT NULL DEFAULT 'enrolled',
    final_grade    DECIMAL(5,2) NULL,
    grade_point    DECIMAL(3,2) NULL,
    remarks        VARCHAR(100) NULL,
    PRIMARY KEY (enrollment_id),
    UNIQUE KEY uq_enrollment (student_id, section_id),
    KEY idx_enroll_section (section_id),
    CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students (student_id),
    CONSTRAINT fk_enroll_section FOREIGN KEY (section_id) REFERENCES sections (section_id),
    CONSTRAINT chk_final_grade CHECK (final_grade IS NULL OR (final_grade >= 0 AND final_grade <= 100))
) ENGINE=InnoDB;

CREATE TABLE attendance (
    attendance_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    enrollment_id    INT UNSIGNED NOT NULL,
    attendance_date  DATE NOT NULL,
    status           ENUM('present','absent','late','excused') NOT NULL DEFAULT 'present',
    remarks          VARCHAR(150) NULL,
    recorded_by      INT UNSIGNED NULL,
    PRIMARY KEY (attendance_id),
    UNIQUE KEY uq_attendance (enrollment_id, attendance_date),
    CONSTRAINT fk_att_enroll   FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id) ON DELETE CASCADE,
    CONSTRAINT fk_att_recorder FOREIGN KEY (recorded_by)   REFERENCES users (user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE grade_scales (
    scale_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    min_percent  DECIMAL(5,2) NOT NULL,
    max_percent  DECIMAL(5,2) NOT NULL,
    letter_grade VARCHAR(5) NULL,
    grade_point  DECIMAL(3,2) NOT NULL,
    is_passing   TINYINT(1) NOT NULL DEFAULT 1,
    description  VARCHAR(60) NULL,
    PRIMARY KEY (scale_id),
    UNIQUE KEY uq_scale_range (min_percent, max_percent),
    CONSTRAINT chk_scale_range CHECK (min_percent <= max_percent)
) ENGINE=InnoDB;

CREATE TABLE grading_components (
    component_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    section_id      INT UNSIGNED NOT NULL,
    component_name  VARCHAR(60) NOT NULL,
    weight_percent  DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (component_id),
    UNIQUE KEY uq_component (section_id, component_name),
    CONSTRAINT fk_gc_section FOREIGN KEY (section_id) REFERENCES sections (section_id) ON DELETE CASCADE,
    CONSTRAINT chk_weight CHECK (weight_percent > 0 AND weight_percent <= 100)
) ENGINE=InnoDB;

CREATE TABLE assessments (
    assessment_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    section_id       INT UNSIGNED NOT NULL,
    component_id     INT UNSIGNED NULL,
    title            VARCHAR(150) NOT NULL,
    description      TEXT NULL,
    assessment_type  ENUM('quiz','assignment','activity','project','exam') NOT NULL DEFAULT 'assignment',
    max_score        DECIMAL(6,2) NOT NULL DEFAULT 100,
    due_date         DATETIME NULL,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (assessment_id),
    KEY idx_assess_section (section_id),
    CONSTRAINT fk_assess_section   FOREIGN KEY (section_id)   REFERENCES sections (section_id) ON DELETE CASCADE,
    CONSTRAINT fk_assess_component FOREIGN KEY (component_id) REFERENCES grading_components (component_id) ON DELETE SET NULL,
    CONSTRAINT chk_max_score CHECK (max_score > 0)
) ENGINE=InnoDB;

CREATE TABLE scores (
    score_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_id  INT UNSIGNED NOT NULL,
    enrollment_id  INT UNSIGNED NOT NULL,
    score          DECIMAL(6,2) NULL,
    feedback       TEXT NULL,
    graded_at      DATETIME NULL,
    PRIMARY KEY (score_id),
    UNIQUE KEY uq_score (assessment_id, enrollment_id),
    CONSTRAINT fk_scores_assess FOREIGN KEY (assessment_id) REFERENCES assessments (assessment_id) ON DELETE CASCADE,
    CONSTRAINT fk_scores_enroll FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id) ON DELETE CASCADE,
    CONSTRAINT chk_score CHECK (score IS NULL OR score >= 0)
) ENGINE=InnoDB;

CREATE TABLE submissions (
    submission_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_id  INT UNSIGNED NOT NULL,
    enrollment_id  INT UNSIGNED NOT NULL,
    file_url       VARCHAR(500) NULL,
    text_answer    TEXT NULL,
    submitted_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_late        TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (submission_id),
    UNIQUE KEY uq_submission (assessment_id, enrollment_id),
    CONSTRAINT fk_sub_assess FOREIGN KEY (assessment_id) REFERENCES assessments (assessment_id) ON DELETE CASCADE,
    CONSTRAINT fk_sub_enroll FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE learning_materials (
    material_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    section_id     INT UNSIGNED NOT NULL,
    uploaded_by    INT UNSIGNED NULL,
    title          VARCHAR(150) NOT NULL,
    description    TEXT NULL,
    material_type  ENUM('file','link','video') NOT NULL DEFAULT 'file',
    resource_url   VARCHAR(500) NOT NULL,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (material_id),
    KEY idx_material_section (section_id),
    CONSTRAINT fk_mat_section  FOREIGN KEY (section_id)  REFERENCES sections (section_id) ON DELETE CASCADE,
    CONSTRAINT fk_mat_uploader FOREIGN KEY (uploaded_by) REFERENCES users (user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE announcements (
    announcement_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    author_id        INT UNSIGNED NULL,
    section_id       INT UNSIGNED NULL,
    title            VARCHAR(150) NOT NULL,
    body             TEXT NOT NULL,
    posted_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at       DATETIME NULL,
    PRIMARY KEY (announcement_id),
    KEY idx_ann_section (section_id),
    CONSTRAINT fk_ann_author  FOREIGN KEY (author_id)  REFERENCES users (user_id) ON DELETE SET NULL,
    CONSTRAINT fk_ann_section FOREIGN KEY (section_id) REFERENCES sections (section_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE messages (
    message_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    sender_id     INT UNSIGNED NOT NULL,
    recipient_id  INT UNSIGNED NOT NULL,
    subject       VARCHAR(150) NULL,
    body          TEXT NOT NULL,
    sent_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    read_at       DATETIME NULL,
    PRIMARY KEY (message_id),
    KEY idx_msg_recipient (recipient_id),
    CONSTRAINT fk_msg_sender    FOREIGN KEY (sender_id)    REFERENCES users (user_id) ON DELETE CASCADE,
    CONSTRAINT fk_msg_recipient FOREIGN KEY (recipient_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE notifications (
    notification_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id          INT UNSIGNED NOT NULL,
    title            VARCHAR(150) NOT NULL,
    message          VARCHAR(500) NOT NULL,
    is_read          TINYINT(1) NOT NULL DEFAULT 0,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (notification_id),
    KEY idx_notif_user (user_id, is_read),
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE fee_types (
    fee_type_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    fee_name        VARCHAR(80) NOT NULL,
    description     VARCHAR(255) NULL,
    default_amount  DECIMAL(10,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (fee_type_id),
    UNIQUE KEY uq_fee_name (fee_name)
) ENGINE=InnoDB;

CREATE TABLE invoices (
    invoice_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    registration_id  INT UNSIGNED NOT NULL,
    invoice_no       VARCHAR(30) NOT NULL,
    issue_date       DATE NOT NULL,
    due_date         DATE NOT NULL,
    total_amount     DECIMAL(10,2) NOT NULL DEFAULT 0,
    status           ENUM('unpaid','partial','paid','cancelled') NOT NULL DEFAULT 'unpaid',
    PRIMARY KEY (invoice_id),
    UNIQUE KEY uq_invoice_no (invoice_no),
    KEY idx_invoice_reg (registration_id),
    CONSTRAINT fk_inv_reg FOREIGN KEY (registration_id) REFERENCES registrations (registration_id),
    CONSTRAINT chk_inv_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE invoice_items (
    item_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    invoice_id   INT UNSIGNED NOT NULL,
    fee_type_id  INT UNSIGNED NOT NULL,
    description  VARCHAR(255) NULL,
    amount       DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (item_id),
    KEY idx_item_invoice (invoice_id),
    CONSTRAINT fk_item_invoice FOREIGN KEY (invoice_id)  REFERENCES invoices (invoice_id) ON DELETE CASCADE,
    CONSTRAINT fk_item_fee     FOREIGN KEY (fee_type_id) REFERENCES fee_types (fee_type_id),
    CONSTRAINT chk_item_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    invoice_id    INT UNSIGNED NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    payment_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    method        ENUM('cash','bank_transfer','gcash','card','check','other') NOT NULL DEFAULT 'cash',
    reference_no  VARCHAR(60) NULL,
    received_by   INT UNSIGNED NULL,
    PRIMARY KEY (payment_id),
    KEY idx_pay_invoice (invoice_id),
    CONSTRAINT fk_pay_invoice  FOREIGN KEY (invoice_id)  REFERENCES invoices (invoice_id),
    CONSTRAINT fk_pay_receiver FOREIGN KEY (received_by) REFERENCES users (user_id) ON DELETE SET NULL,
    CONSTRAINT chk_pay_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE TABLE admission_applications (
    application_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id      INT UNSIGNED NOT NULL,
    term_id         INT UNSIGNED NOT NULL,
    first_name      VARCHAR(60) NOT NULL,
    last_name       VARCHAR(60) NOT NULL,
    email           VARCHAR(120) NOT NULL,
    phone           VARCHAR(25) NULL,
    birth_date      DATE NULL,
    previous_school VARCHAR(150) NULL,
    status          ENUM('pending','under_review','approved','rejected') NOT NULL DEFAULT 'pending',
    applied_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_by     INT UNSIGNED NULL,
    reviewed_at     DATETIME NULL,
    student_id      INT UNSIGNED NULL,
    PRIMARY KEY (application_id),
    KEY idx_app_status (status),
    CONSTRAINT fk_app_program  FOREIGN KEY (program_id)  REFERENCES programs (program_id),
    CONSTRAINT fk_app_term     FOREIGN KEY (term_id)     REFERENCES terms (term_id),
    CONSTRAINT fk_app_reviewer FOREIGN KEY (reviewed_by) REFERENCES users (user_id) ON DELETE SET NULL,
    CONSTRAINT fk_app_student  FOREIGN KEY (student_id)  REFERENCES students (student_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
    log_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id     INT UNSIGNED NULL,
    action      VARCHAR(50) NOT NULL,
    table_name  VARCHAR(60) NULL,
    record_id   VARCHAR(40) NULL,
    details     TEXT NULL,
    ip_address  VARCHAR(45) NULL,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    KEY idx_audit_user (user_id),
    KEY idx_audit_created (created_at),
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

ALTER TABLE departments
    ADD CONSTRAINT fk_dept_head FOREIGN KEY (head_teacher_id)
    REFERENCES teachers (teacher_id) ON DELETE SET NULL;

INSERT INTO roles (role_name, description) VALUES
 ('admin',    'Full system access'),
 ('registrar','Manages enrollment, records, schedules'),
 ('cashier',  'Handles billing and payments'),
 ('teacher',  'Manages classes, grades, attendance'),
 ('student',  'Views classes, grades, submits work'),
 ('guardian', 'Views linked student progress');

INSERT INTO grade_scales (min_percent, max_percent, letter_grade, grade_point, is_passing, description) VALUES
 (96.00,100.00,'A+',1.00,1,'Excellent'),
 (94.00, 95.99,'A', 1.25,1,'Superior'),
 (91.00, 93.99,'A-',1.50,1,'Very Good'),
 (88.00, 90.99,'B+',1.75,1,'Good'),
 (85.00, 87.99,'B', 2.00,1,'Satisfactory'),
 (82.00, 84.99,'B-',2.25,1,'Satisfactory'),
 (79.00, 81.99,'C+',2.50,1,'Fair'),
 (76.00, 78.99,'C', 2.75,1,'Fair'),
 (75.00, 75.99,'C-',3.00,1,'Passing'),
 ( 0.00, 74.99,'F', 5.00,0,'Failed');

