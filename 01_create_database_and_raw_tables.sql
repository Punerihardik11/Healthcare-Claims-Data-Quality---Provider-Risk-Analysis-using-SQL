CREATE DATABASE IF NOT EXISTS healthcare_claims_audit;

USE healthcare_claims_audit;

DROP TABLE IF EXISTS raw_claims;
DROP TABLE IF EXISTS providers;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS payers;

CREATE TABLE providers (
    provider_id INT PRIMARY KEY,
    provider_name VARCHAR(100),
    provider_city VARCHAR(50),
    specialty VARCHAR(50),
    provider_type VARCHAR(50)
);

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    age INT,
    gender VARCHAR(20),
    city VARCHAR(50)
);

CREATE TABLE payers (
    payer_id INT PRIMARY KEY,
    payer_name VARCHAR(100),
    payer_type VARCHAR(50)
);

CREATE TABLE raw_claims (
    raw_row_id INT AUTO_INCREMENT PRIMARY KEY,
    claim_id INT,
    claim_line_id INT,
    patient_id INT,
    provider_id INT,
    payer_id INT,
    service_date DATE,
    claim_date DATE,
    paid_date DATE,
    claim_type VARCHAR(50),
    diagnosis_code VARCHAR(50),
    procedure_code VARCHAR(50),
    claim_amount DECIMAL(10,2),
    paid_amount DECIMAL(10,2),
    claim_status VARCHAR(50),
    denial_reason VARCHAR(100),
    city VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

USE healthcare_claims_audit;

INSERT INTO providers
(provider_id, provider_name, provider_city, specialty, provider_type)
VALUES
(101, 'Ruby Hospital', 'Pune', 'Cardiology', 'Hospital'),
(102, 'Care Clinic', 'Pune', 'General Medicine', 'Clinic'),
(103, 'Apollo Center', 'Mumbai', 'Orthopedics', 'Hospital'),
(104, 'LifeCare Hospital', 'Pune', 'Neurology', 'Hospital'),
(105, 'Wellness Clinic', 'Nashik', 'Dermatology', 'Clinic'),
(106, 'City Diagnostic Lab', 'Pune', 'Diagnostics', 'Lab');

INSERT INTO patients
(patient_id, age, gender, city)
VALUES
(201, 34, 'Male', 'Pune'),
(202, 28, 'Female', 'Pune'),
(203, 45, 'Male', 'Mumbai'),
(204, 52, 'Female', 'Nashik'),
(205, 39, 'Male', 'Pune'),
(206, 61, 'Female', 'Mumbai');

INSERT INTO payers
(payer_id, payer_name, payer_type)
VALUES
(301, 'HDFC Ergo', 'Private Insurance'),
(302, 'Star Health', 'Private Insurance'),
(303, 'Government Health Scheme', 'Government'),
(304, 'Self Pay', 'Patient Paid');

USE healthcare_claims_audit;

INSERT INTO raw_claims
(claim_id, claim_line_id, patient_id, provider_id, payer_id, service_date, claim_date, paid_date,
 claim_type, diagnosis_code, procedure_code, claim_amount, paid_amount, claim_status, denial_reason, city)
VALUES
(1001, 1, 201, 101, 301, '2026-01-03', '2026-01-05', '2026-01-15', 'Inpatient', 'CARD', 'SURG01', 85000, 70000, 'Paid', NULL, 'Pune'),
(1002, 1, 202, 101, 302, '2026-01-05', '2026-01-07', NULL, 'Outpatient', 'GEN', 'CONS01', 12000, 0, 'Denied', 'Missing Documents', 'Pune'),
(1003, 1, 203, 102, 301, '2026-01-09', '2026-01-10', '2026-01-20', 'Lab', 'DIAB', 'LAB01', 8000, 7500, 'Paid', NULL, 'Mumbai'),
(1004, 1, 204, 103, 303, '2026-01-12', '2026-01-15', '2026-01-25', 'Emergency', 'ORTHO', 'XRAY01', 45000, 40000, 'Paid', NULL, 'Nashik'),
(1005, 1, 205, 104, 302, '2026-01-18', '2026-01-20', NULL, 'Inpatient', 'NEURO', 'MRI01', 65000, 0, 'Denied', 'Authorization Missing', 'Pune'),
(1005, 1, 205, 104, 302, '2026-01-18', '2026-01-20', NULL, 'Inpatient', 'NEURO', 'MRI01', 65000, 0, 'Denied', 'Authorization Missing', 'Pune'),
(1006, 1, 201, 999, 301, '2026-01-22', '2026-01-25', '2026-02-05', 'Outpatient', 'GEN', 'CONS01', 10000, 8500, 'Paid', NULL, 'Pune'),
(1007, 1, 202, 102, 399, '2026-02-01', '2026-02-02', NULL, 'Lab', 'CARD', 'LAB02', 18000, 0, 'Denied', 'Not Covered', 'Pune'),
(1008, 1, 299, 103, 304, '2026-02-03', '2026-02-05', '2026-02-10', 'Emergency', 'ORTHO', 'XRAY01', 25000, 22000, 'Paid', NULL, 'Mumbai'),
(1009, 1, 203, 101, 301, '2026-02-08', '2026-02-10', '2026-02-05', 'Outpatient', 'GEN', 'CONS01', 15000, 14000, 'Paid', NULL, ' pune '),
(1010, 1, 204, 104, 303, '2026-02-10', '2026-02-12', NULL, 'Inpatient', 'NEURO', 'MRI01', -5000, 0, 'Denied', 'Incorrect Procedure Code', 'PUNE'),
(1011, 1, 205, 105, 302, '2026-02-14', '2026-02-15', NULL, 'Pharmacy', 'DERM', 'MED01', 7000, 0, 'Denied', '', 'Nashik'),
(1012, 1, 206, 106, 301, '2026-02-17', '2026-02-20', '2026-03-01', 'Lab', 'DIAB', 'LAB01', 9000, 8500, 'paid', NULL, 'Pune'),
(1013, 1, 201, 101, 301, '2026-03-01', '2026-03-03', '2026-03-20', 'Inpatient', 'CARD', 'SURG01', 92000, 80000, 'Paid', NULL, 'Pune'),
(1014, 1, 202, 102, 302, '2026-03-04', '2026-03-06', NULL, 'Outpatient', 'GEN', 'CONS01', 11000, 0, 'Denied', 'Missing Documents', 'Pune'),
(1015, 1, 203, 103, 303, '2026-03-06', '2026-03-08', '2026-03-25', 'Emergency', 'ORTHO', 'XRAY01', 52000, 46000, 'Paid', NULL, 'Mumbai');
