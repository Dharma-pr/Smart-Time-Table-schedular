-- Database schema for Smart Timetable Scheduler

CREATE TABLE teachers (
    teacher_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    designation VARCHAR(50),
    dept_id VARCHAR(10),
    subjects TEXT,
    max_hours_per_week INT,
    min_hours_per_week INT,
    can_teach_across_depts BOOLEAN,
    email VARCHAR(100),
    phone VARCHAR(20)
);

CREATE TABLE students (
    student_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    class_id VARCHAR(10),
    FOREIGN KEY (class_id) REFERENCES classes(class_id)
);

CREATE TABLE courses (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(20),
    dept_id VARCHAR(10),
    semester INT,
    credits INT,
    hours_per_week INT,
    room_type VARCHAR(20),
    prerequisites VARCHAR(100),
    is_elective BOOLEAN
);

CREATE TABLE classes (
    class_id VARCHAR(10) PRIMARY KEY,
    class_name VARCHAR(50),
    dept_id VARCHAR(10),
    semester INT,
    year INT,
    strength INT,
    advisor VARCHAR(10),
    class_representative VARCHAR(10),
    FOREIGN KEY (advisor) REFERENCES teachers(teacher_id),
    FOREIGN KEY (class_representative) REFERENCES students(student_id)
);

CREATE TABLE rooms (
    room_id VARCHAR(10) PRIMARY KEY,
    room_name VARCHAR(100),
    type VARCHAR(20),
    capacity INT
);

CREATE TABLE timetable_slots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    class_id VARCHAR(10),
    course_id VARCHAR(10),
    teacher_id VARCHAR(10),
    room_id VARCHAR(10),
    day_of_week ENUM('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'),
    start_time TIME,
    end_time TIME,
    FOREIGN KEY (class_id) REFERENCES classes(class_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);
