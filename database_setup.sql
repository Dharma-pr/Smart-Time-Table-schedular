-- Database Setup Script for Smart Timetable Scheduler
-- Run this script to initialize the database with sample data

-- Create database
CREATE DATABASE IF NOT EXISTS smart_timetable;
USE smart_timetable;

-- Create tables
CREATE TABLE IF NOT EXISTS teachers (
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

CREATE TABLE IF NOT EXISTS students (
    student_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    class_id VARCHAR(10),
    email VARCHAR(100),
    phone VARCHAR(20),
    roll_number VARCHAR(20),
    FOREIGN KEY (class_id) REFERENCES classes(class_id)
);

CREATE TABLE IF NOT EXISTS courses (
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

CREATE TABLE IF NOT EXISTS classes (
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

CREATE TABLE IF NOT EXISTS rooms (
    room_id VARCHAR(10) PRIMARY KEY,
    room_name VARCHAR(100),
    type VARCHAR(20),
    capacity INT,
    building VARCHAR(50),
    floor VARCHAR(20),
    equipment TEXT
);

CREATE TABLE IF NOT EXISTS timetable_slots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    class_id VARCHAR(10),
    course_id VARCHAR(10),
    teacher_id VARCHAR(10),
    room_id VARCHAR(10),
    day_of_week ENUM('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'),
    start_time TIME,
    end_time TIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (class_id) REFERENCES classes(class_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

-- Insert sample data
INSERT INTO teachers (teacher_id, name, designation, dept_id, subjects, max_hours_per_week, min_hours_per_week, can_teach_across_depts, email, phone) VALUES
('T001', 'Dr. Rajesh Mehta', 'HOD', 'CSE', 'Data Structures,Algorithms,Database Systems', 12, 8, 1, 'rajesh@university.edu', '+91-9876543210'),
('T002', 'Prof. Priya Sharma', 'Professor', 'CSE', 'Machine Learning,AI,Deep Learning', 16, 12, 1, 'priya@university.edu', '+91-9876543211'),
('T003', 'Dr. Amit Kumar', 'Associate Professor', 'CSE', 'Computer Networks,Operating Systems', 18, 14, 0, 'amit@university.edu', '+91-9876543212'),
('T004', 'Ms. Sunita Patel', 'Assistant Professor', 'CSE', 'Programming,Software Engineering', 20, 16, 0, 'sunita@university.edu', '+91-9876543213'),
('T005', 'Mr. Ravi Singh', 'Junior Professor', 'CSE', 'Basic Programming,Mathematics', 22, 18, 0, 'ravi@university.edu', '+91-9876543214'),
('T006', 'Dr. Neha Gupta', 'HOD', 'AI', 'Machine Learning,Deep Learning,NLP', 12, 8, 1, 'neha@university.edu', '+91-9876543215'),
('T007', 'Prof. Vikram Joshi', 'Professor', 'AI', 'Computer Vision,Robotics', 16, 12, 1, 'vikram@university.edu', '+91-9876543216'),
('T008', 'Dr. Kavya Reddy', 'Associate Professor', 'BDA', 'Big Data Analytics,Statistics', 18, 14, 0, 'kavya@university.edu', '+91-9876543217'),
('T009', 'Ms. Pooja Agarwal', 'Assistant Professor', 'PHY', 'Physics-I,Physics-II,Quantum Physics', 20, 16, 1, 'pooja@university.edu', '+91-9876543218'),
('T010', 'Dr. Suresh Nair', 'Professor', 'MAT', 'Calculus,Linear Algebra,Discrete Mathematics', 16, 12, 1, 'suresh@university.edu', '+91-9876543219');

INSERT INTO courses (course_id, course_name, course_code, dept_id, semester, credits, hours_per_week, room_type, prerequisites, is_elective) VALUES
('C001', 'Data Structures and Algorithms', 'CSE201', 'CSE', 3, 4, 4, 'Lab', 'C005', 0),
('C002', 'Machine Learning Fundamentals', 'AI301', 'AI', 5, 4, 4, 'Lab', 'C001', 0),
('C003', 'Deep Learning', 'AI401', 'AI', 7, 3, 3, 'Lab', 'C002', 1),
('C004', 'Computer Vision', 'AI402', 'AI', 7, 3, 3, 'Lab', 'C002', 1),
('C005', 'Programming Fundamentals', 'CSE101', 'CSE', 1, 4, 4, 'Lab', 'None', 0),
('C006', 'Database Management Systems', 'CSE301', 'CSE', 5, 4, 4, 'Lab', 'C001', 0),
('C007', 'Computer Networks', 'CSE302', 'CSE', 5, 3, 3, 'Classroom', 'C005', 0),
('C008', 'Operating Systems', 'CSE303', 'CSE', 5, 3, 3, 'Classroom', 'C001', 0),
('C009', 'Big Data Analytics', 'BDA301', 'BDA', 5, 4, 4, 'Lab', 'C001', 0),
('C010', 'Physics-I', 'PHY101', 'PHY', 1, 3, 3, 'Classroom', 'None', 0),
('C011', 'Calculus-I', 'MAT101', 'MAT', 1, 4, 4, 'Classroom', 'None', 0),
('C012', 'Chemistry-I', 'CHE101', 'CHE', 1, 3, 3, 'Classroom', 'None', 0);

INSERT INTO rooms (room_id, room_name, type, capacity, building, floor, equipment) VALUES
('CR01', 'Classroom 1', 'Classroom', 60, 'Main Block', '1st Floor', 'Projector,WiFi,AC'),
('CR02', 'Classroom 2', 'Classroom', 55, 'Main Block', '1st Floor', 'Projector,WiFi,AC'),
('CR03', 'Smart Classroom A', 'Classroom', 80, 'Main Block', '2nd Floor', 'Smart Board,WiFi,AC,Audio System'),
('CR04', 'Lecture Hall 1', 'Classroom', 120, 'Academic Block', 'Ground Floor', 'Projector,Mic,WiFi,AC'),
('LAB01', 'AI Lab 1', 'Lab', 40, 'Tech Block', '2nd Floor', 'High-end PCs,GPU Servers,WiFi,AC'),
('LAB02', 'AI Lab 2', 'Lab', 35, 'Tech Block', '2nd Floor', 'High-end PCs,GPU Servers,WiFi,AC'),
('LAB03', 'CSE Lab 1', 'Lab', 45, 'Tech Block', '1st Floor', 'PCs,Servers,WiFi,AC'),
('LAB04', 'CSE Lab 2', 'Lab', 40, 'Tech Block', '1st Floor', 'PCs,Servers,WiFi,AC'),
('LAB05', 'Database Lab', 'Lab', 35, 'Tech Block', '3rd Floor', 'PCs,Database Servers,WiFi,AC'),
('LAB06', 'Big Data Lab', 'Lab', 30, 'Research Block', '1st Floor', 'High-end PCs,Hadoop Cluster,WiFi,AC');

INSERT INTO classes (class_id, class_name, dept_id, semester, year, strength, advisor, class_representative) VALUES
('CL001', 'CSE-Sem1-A', 'CSE', 1, 2025, 45, 'T001', 'S001'),
('CL002', 'CSE-Sem1-B', 'CSE', 1, 2025, 44, 'T003', 'S046'),
('CL003', 'CSE-Sem3-A', 'CSE', 3, 2024, 42, 'T002', 'S091'),
('CL004', 'CSE-Sem5-A', 'CSE', 5, 2023, 38, 'T001', 'S175'),
('CL005', 'AI-Sem1-A', 'AI', 1, 2025, 40, 'T006', 'S247'),
('CL006', 'AI-Sem5-A', 'AI', 5, 2023, 35, 'T006', 'S325'),
('CL007', 'AI-Sem7-A', 'AI', 7, 2022, 32, 'T007', 'S393'),
('CL008', 'BDA-Sem5-A', 'BDA', 5, 2023, 32, 'T008', 'S490');

INSERT INTO students (student_id, name, class_id, email, phone, roll_number) VALUES
('S001', 'Aarav Kumar', 'CL001', 'aarav@university.edu', '+91-9876543210', 'CSE2025001'),
('S002', 'Vivaan Singh', 'CL001', 'vivaan@university.edu', '+91-9876543211', 'CSE2025002'),
('S003', 'Aditya Sharma', 'CL001', 'aditya@university.edu', '+91-9876543212', 'CSE2025003'),
('S004', 'Vihaan Patel', 'CL001', 'vihaan@university.edu', '+91-9876543213', 'CSE2025004'),
('S005', 'Arjun Gupta', 'CL001', 'arjun@university.edu', '+91-9876543214', 'CSE2025005'),
('S046', 'Anaya Reddy', 'CL002', 'anaya@university.edu', '+91-9876543255', 'CSE2025046'),
('S091', 'Ira Joshi', 'CL003', 'ira@university.edu', '+91-9876543300', 'CSE2024091'),
('S175', 'Myra Khan', 'CL004', 'myra@university.edu', '+91-9876543384', 'CSE2023175'),
('S247', 'Anika Nair', 'CL005', 'anika@university.edu', '+91-9876543456', 'AI2025247'),
('S325', 'Navya Verma', 'CL006', 'navya@university.edu', '+91-9876543534', 'AI2023325'),
('S393', 'Diya Agarwal', 'CL007', 'diya@university.edu', '+91-9876543602', 'AI2022393'),
('S490', 'Sara Mehta', 'CL008', 'sara@university.edu', '+91-9876543699', 'BDA2023490');

-- Insert sample timetable data
INSERT INTO timetable_slots (class_id, course_id, teacher_id, room_id, day_of_week, start_time, end_time) VALUES
('CL001', 'C005', 'T001', 'LAB03', 'Monday', '09:00:00', '10:00:00'),
('CL001', 'C010', 'T009', 'CR01', 'Monday', '10:00:00', '11:00:00'),
('CL001', 'C011', 'T010', 'CR02', 'Monday', '11:00:00', '12:00:00'),
('CL001', 'C012', 'T009', 'CR01', 'Tuesday', '09:00:00', '10:00:00'),
('CL001', 'C005', 'T001', 'LAB03', 'Tuesday', '10:00:00', '11:00:00'),
('CL001', 'C011', 'T010', 'CR02', 'Tuesday', '11:00:00', '12:00:00'),
('CL001', 'C010', 'T009', 'CR01', 'Wednesday', '09:00:00', '10:00:00'),
('CL001', 'C012', 'T009', 'CR01', 'Wednesday', '10:00:00', '11:00:00'),
('CL001', 'C005', 'T001', 'LAB03', 'Wednesday', '11:00:00', '12:00:00'),
('CL001', 'C011', 'T010', 'CR02', 'Thursday', '09:00:00', '10:00:00'),
('CL001', 'C010', 'T009', 'CR01', 'Thursday', '10:00:00', '11:00:00'),
('CL001', 'C012', 'T009', 'CR01', 'Thursday', '11:00:00', '12:00:00'),
('CL001', 'C005', 'T001', 'LAB03', 'Friday', '09:00:00', '10:00:00'),
('CL001', 'C011', 'T010', 'CR02', 'Friday', '10:00:00', '11:00:00'),
('CL001', 'C010', 'T009', 'CR01', 'Friday', '11:00:00', '12:00:00'),
('CL003', 'C001', 'T002', 'LAB03', 'Monday', '10:00:00', '11:00:00'),
('CL003', 'C007', 'T003', 'CR03', 'Monday', '11:00:00', '12:00:00'),
('CL003', 'C001', 'T002', 'LAB03', 'Tuesday', '09:00:00', '10:00:00'),
('CL003', 'C007', 'T003', 'CR03', 'Tuesday', '10:00:00', '11:00:00'),
('CL003', 'C001', 'T002', 'LAB03', 'Wednesday', '09:00:00', '10:00:00'),
('CL003', 'C007', 'T003', 'CR03', 'Wednesday', '10:00:00', '11:00:00'),
('CL003', 'C001', 'T002', 'LAB03', 'Thursday', '09:00:00', '10:00:00'),
('CL003', 'C007', 'T003', 'CR03', 'Thursday', '10:00:00', '11:00:00'),
('CL003', 'C001', 'T002', 'LAB03', 'Friday', '09:00:00', '10:00:00'),
('CL003', 'C007', 'T003', 'CR03', 'Friday', '10:00:00', '11:00:00'),
('CL006', 'C002', 'T006', 'LAB01', 'Monday', '14:00:00', '15:00:00'),
('CL006', 'C009', 'T008', 'LAB06', 'Monday', '15:00:00', '16:00:00'),
('CL006', 'C002', 'T006', 'LAB01', 'Tuesday', '14:00:00', '15:00:00'),
('CL006', 'C009', 'T008', 'LAB06', 'Tuesday', '15:00:00', '16:00:00'),
('CL006', 'C002', 'T006', 'LAB01', 'Wednesday', '14:00:00', '15:00:00'),
('CL006', 'C009', 'T008', 'LAB06', 'Wednesday', '15:00:00', '16:00:00'),
('CL006', 'C002', 'T006', 'LAB01', 'Thursday', '14:00:00', '15:00:00'),
('CL006', 'C009', 'T008', 'LAB06', 'Thursday', '15:00:00', '16:00:00'),
('CL006', 'C002', 'T006', 'LAB01', 'Friday', '14:00:00', '15:00:00'),
('CL006', 'C009', 'T008', 'LAB06', 'Friday', '15:00:00', '16:00:00');

SELECT 'Database setup completed successfully!' as message;
