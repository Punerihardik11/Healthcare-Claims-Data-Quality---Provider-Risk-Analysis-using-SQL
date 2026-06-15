USE healthcare_claims_audit;

DROP TABLE IF EXISTS clean_claims;

USE healthcare_claims_audit;

-- =====================================================
-- Phase 2: SQL Data Cleaning
-- Project: Healthcare Claims Data Quality & Provider Risk Analysis
-- Goal: Create clean_claims table from raw_claims
-- =====================================================

DROP TABLE IF EXISTS clean_claims;

CREATE TABLE clean_claims AS
SELECT
    raw_row_id,
    claim_id,
    claim_line_id,
    patient_id,
    provider_id,
    payer_id,
    service_date,
    claim_date,
    paid_date,

    TRIM(claim_type) AS claim_type,
    TRIM(diagnosis_code) AS diagnosis_code,
    TRIM(procedure_code) AS procedure_code,

    claim_amount,
    paid_amount,

    CASE
        WHEN LOWER(TRIM(claim_status)) = 'paid' THEN 'Paid'
        WHEN LOWER(TRIM(claim_status)) = 'denied' THEN 'Denied'
        WHEN LOWER(TRIM(claim_status)) = 'approved' THEN 'Approved'
        WHEN LOWER(TRIM(claim_status)) = 'pending' THEN 'Pending'
        ELSE TRIM(claim_status)
    END AS claim_status,

    CASE
        WHEN denial_reason IS NULL OR TRIM(denial_reason) = '' THEN NULL
        ELSE TRIM(denial_reason)
    END AS denial_reason,

    CASE
        WHEN LOWER(TRIM(city)) = 'pune' THEN 'Pune'
        WHEN LOWER(TRIM(city)) = 'mumbai' THEN 'Mumbai'
        WHEN LOWER(TRIM(city)) = 'Nashik' THEN 'Nashik'
        ELSE TRIM(city)
    END AS city,

    CASE
        WHEN paid_date IS NOT NULL THEN DATEDIFF(paid_date, claim_date)
        ELSE NULL
    END AS processing_days,

    created_at

FROM (
    SELECT
        rc.*,
        ROW_NUMBER() OVER (
            PARTITION BY
                claim_id,
                claim_line_id,
                patient_id,
                provider_id,
                payer_id,
                service_date,
                claim_date,
                paid_date,
                claim_type,
                diagnosis_code,
                procedure_code,
                claim_amount,
                paid_amount,
                claim_status,
                denial_reason,
                city
            ORDER BY raw_row_id
        ) AS rn
    FROM raw_claims rc
) ranked_claims
WHERE rn = 1;

USE healthcare_claims_audit;

DROP TABLE IF EXISTS clean_claims;

CREATE TABLE clean_claims AS
SELECT
    raw_row_id,
    claim_id,
    claim_line_id,
    patient_id,
    provider_id,
    payer_id,
    service_date,
    claim_date,
    paid_date,

    TRIM(claim_type) AS claim_type,
    TRIM(diagnosis_code) AS diagnosis_code,
    TRIM(procedure_code) AS procedure_code,

    claim_amount,
    paid_amount,

    CASE
        WHEN LOWER(TRIM(claim_status)) = 'paid' THEN 'Paid'
        WHEN LOWER(TRIM(claim_status)) = 'denied' THEN 'Denied'
        WHEN LOWER(TRIM(claim_status)) = 'approved' THEN 'Approved'
        WHEN LOWER(TRIM(claim_status)) = 'pending' THEN 'Pending'
        ELSE TRIM(claim_status)
    END AS claim_status,

    CASE
        WHEN denial_reason IS NULL OR TRIM(denial_reason) = '' THEN NULL
        ELSE TRIM(denial_reason)
    END AS denial_reason,

    CASE
        WHEN LOWER(TRIM(city)) = 'pune' THEN 'Pune'
        WHEN LOWER(TRIM(city)) = 'mumbai' THEN 'Mumbai'
        WHEN LOWER(TRIM(city)) = 'nashik' THEN 'Nashik'
        ELSE TRIM(city)
    END AS city,

    CASE
        WHEN paid_date IS NOT NULL THEN DATEDIFF(paid_date, claim_date)
        ELSE NULL
    END AS processing_days,

    created_at

FROM (
    SELECT
        rc.*,
        ROW_NUMBER() OVER (
            PARTITION BY
                claim_id,
                claim_line_id,
                patient_id,
                provider_id,
                payer_id,
                service_date,
                claim_date,
                paid_date,
                claim_type,
                diagnosis_code,
                procedure_code,
                claim_amount,
                paid_amount,
                claim_status,
                denial_reason,
                city
            ORDER BY raw_row_id
        ) AS rn
    FROM raw_claims rc
) ranked_claims
WHERE rn = 1;

SELECT *
FROM clean_claims
ORDER BY claim_id;

SELECT
    'raw_claims' AS table_name,
    COUNT(*) AS row_count
FROM raw_claims

UNION ALL

SELECT
    'clean_claims' AS table_name,
    COUNT(*) AS row_count
FROM clean_claims;

SELECT
    claim_id,
    COUNT(*) AS claim_count
FROM clean_claims
GROUP BY claim_id
HAVING COUNT(*) > 1;

SELECT
    claim_status,
    COUNT(*) AS status_count
FROM clean_claims
GROUP BY claim_status
ORDER BY status_count DESC;

SELECT
    city,
    COUNT(*) AS city_count
FROM clean_claims
GROUP BY city
ORDER BY city_count DESC;

SELECT
    claim_status,
    denial_reason,
    COUNT(*) AS row_count
FROM clean_claims
GROUP BY claim_status, denial_reason
ORDER BY claim_status;

SELECT
    claim_id,
    claim_amount,
    claim_status
FROM clean_claims
WHERE claim_amount < 0;

SELECT
    claim_id,
    claim_date,
    paid_date,
    processing_days
FROM clean_claims
WHERE processing_days < 0;

SELECT
    COUNT(*) AS clean_total_rows,
    COUNT(DISTINCT claim_id) AS clean_unique_claims,
    MIN(claim_amount) AS min_claim_amount,
    MAX(claim_amount) AS max_claim_amount,
    AVG(claim_amount) AS avg_claim_amount
FROM clean_claims;

-- Phase 2 Results:
-- raw_claims row count = 16
-- clean_claims row count = 15
-- Exact duplicate claim_id 1005 was removed.
-- claim_status standardized to Paid and Denied.
-- city standardized to Pune, Mumbai, Nashik.
-- Blank denial_reason values converted to NULL.
-- Negative claim amount still exists: claim_id 1010, claim_amount -5000.
-- Invalid processing_days still exists: claim_id 1009, processing_days -5.
-- These suspicious records were kept for audit instead of deleting blindly.