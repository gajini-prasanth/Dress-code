-- ==========================================================
-- DressGuard AI: AI-Powered Student Dress Code Detection
-- Database: dressguard_ai (MySQL 8.x / MariaDB)
-- ==========================================================

CREATE DATABASE IF NOT EXISTS `dressguard_ai` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `dressguard_ai`;

-- 1. Roles Table
CREATE TABLE IF NOT EXISTS `roles` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Users Table (Staff & Admins)
CREATE TABLE IF NOT EXISTS `users` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `username` VARCHAR(50) NOT NULL UNIQUE,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `full_name` VARCHAR(100) NOT NULL,
    `role_id` BIGINT NOT NULL,
    `department` VARCHAR(100),
    `status` VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Students Table
CREATE TABLE IF NOT EXISTS `students` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `student_id` VARCHAR(50) NOT NULL UNIQUE,
    `register_number` VARCHAR(50) NOT NULL UNIQUE,
    `full_name` VARCHAR(100) NOT NULL,
    `class_name` VARCHAR(50) NOT NULL,
    `department` VARCHAR(100) NOT NULL,
    `section` VARCHAR(10) NOT NULL,
    `profile_image` VARCHAR(255),
    `status` VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Dress Code Rules Table
CREATE TABLE IF NOT EXISTS `dress_code_rules` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `rule_name` VARCHAR(100) NOT NULL,
    `department` VARCHAR(100) NOT NULL,
    `required_shirt_type` VARCHAR(100) NOT NULL,
    `required_trouser_type` VARCHAR(100) NOT NULL,
    `required_footwear` VARCHAR(100) NOT NULL,
    `id_card_mandatory` BOOLEAN NOT NULL DEFAULT TRUE,
    `uniform_colors` VARCHAR(255) NOT NULL,
    `permitted_accessories` VARCHAR(255),
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Detection Records Table
CREATE TABLE IF NOT EXISTS `detection_records` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `detection_code` VARCHAR(50) NOT NULL UNIQUE,
    `student_id` BIGINT,
    `original_image_path` VARCHAR(255) NOT NULL,
    `annotated_image_path` VARCHAR(255),
    `overall_status` VARCHAR(50) NOT NULL, -- COMPLIANT, POTENTIAL_VIOLATION, REQUIRES_REVIEW, ANALYSIS_FAILED
    `overall_confidence` DOUBLE NOT NULL DEFAULT 0.0,
    `is_demo_mode` BOOLEAN NOT NULL DEFAULT FALSE,
    `ai_message` TEXT,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `analyzed_by_user_id` BIGINT,
    CONSTRAINT `fk_det_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_det_user` FOREIGN KEY (`analyzed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Detection Objects Table (BBoxes & AI Confidence)
CREATE TABLE IF NOT EXISTS `detection_objects` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `detection_record_id` BIGINT NOT NULL,
    `class_name` VARCHAR(100) NOT NULL, -- uniform_shirt, uniform_trouser, id_card, casual_shoes, slippers, etc.
    `confidence` DOUBLE NOT NULL,
    `status` VARCHAR(50) NOT NULL, -- DETECTED, NOT_DETECTED, UNCERTAIN
    `bbox_x1` DOUBLE,
    `bbox_y1` DOUBLE,
    `bbox_x2` DOUBLE,
    `bbox_y2` DOUBLE,
    CONSTRAINT `fk_det_obj_record` FOREIGN KEY (`detection_record_id`) REFERENCES `detection_records` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Violations Table
CREATE TABLE IF NOT EXISTS `violations` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `violation_code` VARCHAR(50) NOT NULL UNIQUE,
    `detection_record_id` BIGINT NOT NULL,
    `student_id` BIGINT,
    `violation_type` VARCHAR(100) NOT NULL, -- MISSING_ID_CARD, NON_UNIFORM_SHIRT, IMPROPER_FOOTWEAR, etc.
    `severity` VARCHAR(20) NOT NULL DEFAULT 'MEDIUM', -- LOW, MEDIUM, HIGH
    `status` VARCHAR(50) NOT NULL DEFAULT 'PENDING_REVIEW', -- PENDING_REVIEW, APPROVED, REJECTED
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_viol_record` FOREIGN KEY (`detection_record_id`) REFERENCES `detection_records` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_viol_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Violation Reviews Table (Staff Decisions)
CREATE TABLE IF NOT EXISTS `violation_reviews` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `violation_id` BIGINT NOT NULL,
    `reviewed_by_user_id` BIGINT NOT NULL,
    `decision` VARCHAR(50) NOT NULL, -- APPROVED, REJECTED
    `staff_remarks` TEXT,
    `reviewed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_rev_violation` FOREIGN KEY (`violation_id`) REFERENCES `violations` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_rev_user` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================================
-- SEED DATA
-- Default Passwords are all BCrypt encrypted: "password123"
-- $2a$10$7Z4vL0wPZz7.qX1yK0p1teY9H5q3F0I0h2fXnZ3kR4gN0Z4o8K6mC -> standard bcrypt for password123
-- ==========================================================

-- Roles
INSERT IGNORE INTO `roles` (`id`, `name`) VALUES 
(1, 'ROLE_ADMIN'),
(2, 'ROLE_STAFF');

-- Users
-- Password: password123 ($2a$10$w8k2r.w0QvXkU6w.4qH6veHjQ6yMlh79bQ0t30qP.g06t61j2/oIq)
INSERT IGNORE INTO `users` (`id`, `username`, `email`, `password`, `full_name`, `role_id`, `department`, `status`) VALUES 
(1, 'admin', 'admin@dressguard.edu', '$2a$10$w8k2r.w0QvXkU6w.4qH6veHjQ6yMlh79bQ0t30qP.g06t61j2/oIq', 'Chief Administrator', 1, 'Administration', 'ACTIVE'),
(2, 'staff_john', 'john.doe@dressguard.edu', '$2a$10$w8k2r.w0QvXkU6w.4qH6veHjQ6yMlh79bQ0t30qP.g06t61j2/oIq', 'Prof. John Doe', 2, 'Computer Science', 'ACTIVE'),
(3, 'staff_sarah', 'sarah.connor@dressguard.edu', '$2a$10$w8k2r.w0QvXkU6w.4qH6veHjQ6yMlh79bQ0t30qP.g06t61j2/oIq', 'Prof. Sarah Connor', 2, 'Electronics & Comm', 'ACTIVE');

-- Dress Code Rules
INSERT IGNORE INTO `dress_code_rules` (`id`, `rule_name`, `department`, `required_shirt_type`, `required_trouser_type`, `required_footwear`, `id_card_mandatory`, `uniform_colors`, `permitted_accessories`, `is_active`) VALUES 
(1, 'Standard Engineering Uniform', 'Computer Science', 'Formal Sky Blue Collared Shirt', 'Navy Blue Formal Trousers', 'Formal Black Leather Shoes', 1, 'Sky Blue, Navy Blue, Black', 'Analog Watch, Plain Black Belt', 1),
(2, 'Electronics Uniform Policy', 'Electronics & Comm', 'Formal Light Grey Collared Shirt', 'Charcoal Grey Formal Trousers', 'Formal Black or Dark Brown Shoes', 1, 'Light Grey, Charcoal, Black', 'Watch, Dark Belt', 1);

-- 10 Sample Students
INSERT IGNORE INTO `students` (`id`, `student_id`, `register_number`, `full_name`, `class_name`, `department`, `section`, `profile_image`, `status`) VALUES
(1, 'STU2026001', '910023104001', 'Aarav Sharma', 'Final Year B.Tech', 'Computer Science', 'A', 'profiles/stu1.jpg', 'ACTIVE'),
(2, 'STU2026002', '910023104002', 'Ananya Patel', 'Final Year B.Tech', 'Computer Science', 'A', 'profiles/stu2.jpg', 'ACTIVE'),
(3, 'STU2026003', '910023104003', 'Rohan Verma', 'Third Year B.Tech', 'Computer Science', 'B', 'profiles/stu3.jpg', 'ACTIVE'),
(4, 'STU2026004', '910023104004', 'Sneha Kulkarni', 'Third Year B.Tech', 'Computer Science', 'B', 'profiles/stu4.jpg', 'ACTIVE'),
(5, 'STU2026005', '910023104005', 'Vikram Malhotra', 'Second Year B.Tech', 'Computer Science', 'A', 'profiles/stu5.jpg', 'ACTIVE'),
(6, 'STU2026006', '910023106001', 'Priya Sundaram', 'Final Year B.Tech', 'Electronics & Comm', 'A', 'profiles/stu6.jpg', 'ACTIVE'),
(7, 'STU2026007', '910023106002', 'Aditya Joshi', 'Third Year B.Tech', 'Electronics & Comm', 'A', 'profiles/stu7.jpg', 'ACTIVE'),
(8, 'STU2026008', '910023106003', 'Divya Nair', 'Second Year B.Tech', 'Electronics & Comm', 'B', 'profiles/stu8.jpg', 'ACTIVE'),
(9, 'STU2026009', '910023104006', 'Karan Singhania', 'First Year B.Tech', 'Computer Science', 'C', 'profiles/stu9.jpg', 'ACTIVE'),
(10, 'STU2026010', '910023104007', 'Meera Rajput', 'First Year B.Tech', 'Computer Science', 'C', 'profiles/stu10.jpg', 'ACTIVE');

