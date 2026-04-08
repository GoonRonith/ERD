-- =========================
-- SPECIALTIES
-- =========================
CREATE TABLE `specialties` (
  `specialty_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`specialty_id`),
  UNIQUE KEY `name` (`name`)
);
-- Relationship:
-- 1 Specialty → MANY Doctors (1:N)

-- =========================
-- DOCTORS
-- =========================
CREATE TABLE `doctors` (
  `doctor_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `specialty_id` int(11) NOT NULL,
  `qualification` varchar(255) DEFAULT NULL,
  `is_verified` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`doctor_id`),
  UNIQUE KEY `email` (`email`),
  KEY `specialty_id` (`specialty_id`),
  CONSTRAINT `doctors_ibfk_1` FOREIGN KEY (`specialty_id`) REFERENCES `specialties` (`specialty_id`)
);
-- Relationship:
-- MANY Doctors → 1 Specialty (N:1)

-- =========================
-- PATIENTS
-- =========================
CREATE TABLE `patients` (
  `patient_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(15) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`patient_id`),
  UNIQUE KEY `phone` (`phone`),
  UNIQUE KEY `email` (`email`)
);
-- Relationship:
-- 1 Patient → MANY Appointments (1:N)

-- =========================
-- SLOTS
-- =========================
CREATE TABLE `slots` (
  `slot_id` int(11) NOT NULL AUTO_INCREMENT,
  `doctor_id` int(11) NOT NULL,
  `slot_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `status` enum('available','booked') DEFAULT 'available',
  PRIMARY KEY (`slot_id`),
  KEY `doctor_id` (`doctor_id`),
  CONSTRAINT `slots_ibfk_1` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`)
);
-- Relationship:
-- 1 Doctor → MANY Slots (1:N)

-- =========================
-- APPOINTMENTS
-- =========================
CREATE TABLE `appointments` (
  `appointment_id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `doctor_id` int(11) NOT NULL,
  `slot_id` int(11) NOT NULL,
  `status` enum('scheduled','completed','cancelled','no_show') DEFAULT 'scheduled',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`appointment_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  KEY `slot_id` (`slot_id`),
  CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`),
  CONSTRAINT `appointments_ibfk_3` FOREIGN KEY (`slot_id`) REFERENCES `slots` (`slot_id`)
);
-- Relationships:
-- 1 Patient → MANY Appointments (1:N)
-- 1 Doctor → MANY Appointments (1:N)
-- 1 Slot → 1 Appointment (1:1) (practically enforced by booking logic)

-- =========================
-- CONSULTATIONS
-- =========================
CREATE TABLE `consultations` (
  `consultation_id` int(11) NOT NULL AUTO_INCREMENT,
  `appointment_id` int(11) DEFAULT NULL,
  `diagnosis` text DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`consultation_id`),
  UNIQUE KEY `appointment_id` (`appointment_id`),
  CONSTRAINT `consultations_ibfk_1` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`)
);
-- Relationship:
-- 1 Appointment → 0 or 1 Consultation (1:1 optional)

-- =========================
-- DIAGNOSTIC TESTS
-- =========================
CREATE TABLE `diagnostic_tests` (
  `test_id` int(11) NOT NULL AUTO_INCREMENT,
  `test_name` varchar(100) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`test_id`),
  UNIQUE KEY `test_name` (`test_name`)
);
-- Relationship:
-- Independent master table

-- =========================
-- CONSULTATION_TESTS
-- =========================
CREATE TABLE `consultation_tests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `consultation_id` int(11) NOT NULL,
  `test_id` int(11) NOT NULL,
  `status` enum('prescribed','completed') DEFAULT 'prescribed',
  PRIMARY KEY (`id`),
  KEY `consultation_id` (`consultation_id`),
  KEY `test_id` (`test_id`),
  CONSTRAINT `consultation_tests_ibfk_1` FOREIGN KEY (`consultation_id`) REFERENCES `consultations` (`consultation_id`),
  CONSTRAINT `consultation_tests_ibfk_2` FOREIGN KEY (`test_id`) REFERENCES `diagnostic_tests` (`test_id`)
);
-- Relationships:
-- 1 Consultation → MANY Consultation_Tests (1:N)
-- 1 Test → MANY Consultation_Tests (1:N)
-- Overall: Consultation ↔ Tests = MANY-to-MANY (M:N)

-- =========================
-- REPORTS
-- =========================
CREATE TABLE `reports` (
  `report_id` int(11) NOT NULL AUTO_INCREMENT,
  `consultation_test_id` int(11) DEFAULT NULL,
  `result` text DEFAULT NULL,
  `file_url` varchar(255) DEFAULT NULL,
  `generated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`report_id`),
  UNIQUE KEY `consultation_test_id` (`consultation_test_id`),
  CONSTRAINT `reports_ibfk_1` FOREIGN KEY (`consultation_test_id`) REFERENCES `consultation_tests` (`id`)
);
-- Relationship:
-- 1 Consultation_Test → 1 Report (1:1)

-- =========================
-- PAYMENTS
-- =========================
CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL AUTO_INCREMENT,
  `appointment_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` enum('upi','card','cash','netbanking') NOT NULL,
  `transaction_id` varchar(100) DEFAULT NULL,
  `status` enum('success','failed','pending') NOT NULL,
  `payment_date` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `transaction_id` (`transaction_id`),
  KEY `appointment_id` (`appointment_id`),
  CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`)
);
-- Relationship:
-- 1 Appointment → MANY Payments (1:N) (supports retries / partial payments)