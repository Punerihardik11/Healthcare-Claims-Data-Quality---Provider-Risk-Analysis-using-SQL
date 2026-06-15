USE healthcare_claims_audit;

SELECT *
FROM raw_claims
ORDER BY raw_row_id;

-- Query 2: Count total rows and unique claims.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT claim_id) AS unique_claims
FROM raw_claims;
-- total_rows = 16
-- unique_claims = 15 
-- total_rows > unique_claims
-- 1 duplicate claim ID


-- Find duplicate claim ID 
SELECT
    claim_id,
    COUNT(*) AS duplicate_count
FROM raw_claims
GROUP BY claim_id
HAVING COUNT(*) > 1;
-- claim_id : 1005, duplicate_count : 2

-- Check null or blank values 
SELECT
    SUM(CASE WHEN patient_id IS NULL THEN 1 ELSE 0 END) AS missing_patient_id,
    SUM(CASE WHEN provider_id IS NULL THEN 1 ELSE 0 END) AS missing_provider_id,
    SUM(CASE WHEN payer_id IS NULL THEN 1 ELSE 0 END) AS missing_payer_id,
    SUM(CASE WHEN claim_amount IS NULL THEN 1 ELSE 0 END) AS missing_claim_amount,
    SUM(CASE WHEN claim_status IS NULL OR TRIM(claim_status) = '' THEN 1 ELSE 0 END) AS missing_claim_status,
    SUM(CASE WHEN denial_reason IS NULL OR TRIM(denial_reason) = '' THEN 1 ELSE 0 END) AS blank_denial_reason
FROM raw_claims;
-- all have 0 missing values except for blank_denial_reason it has 10 missing values

-- Claim amount range :
SELECT
    MIN(claim_amount) AS min_claim_amount,
    MAX(claim_amount) AS max_claim_amount,
    AVG(claim_amount) AS avg_claim_amount
FROM raw_claims;
-- min_claim_amount : -5000.00
-- max_claim_amount : 92000.00
-- avg_claim_amount : 32125.000000
-- Meaning : negative claim amount exists, so data is not clean.

-- Check date range:
SELECT
    MIN(service_date) AS first_service_date,
    MAX(service_date) AS last_service_date,
    MIN(claim_date) AS first_claim_date,
    MAX(claim_date) AS last_claim_date,
    MIN(paid_date) AS first_paid_date,
    MAX(paid_date) AS last_paid_date
FROM raw_claims;
-- Date range:
-- Service dates: 2026-01-03 to 2026-03-06
-- Claim dates: 2026-01-05 to 2026-03-08
-- Paid dates: 2026-01-15 to 2026-03-25

-- Invalid date logic:
SELECT
    raw_row_id,
    claim_id,
    service_date,
    claim_date,
    paid_date
FROM raw_claims
WHERE claim_date < service_date
   OR paid_date < claim_date;
-- Invalid date row found:
-- raw_row_id = 10
-- claim_id = 1009
-- Problem: paid_date = 2026-02-05 is before claim_date = 2026-02-10

-- Check claim status values:
SELECT
    claim_status,
    COUNT(*) AS status_count
FROM raw_claims
GROUP BY claim_status
ORDER BY status_count DESC;

SELECT
    claim_status,
    COUNT(*) AS status_count
FROM raw_claims
GROUP BY BINARY claim_status, claim_status
ORDER BY status_count DESC;

-- Now we confirmed:
-- Paid = 8
-- Denied = 7
-- paid = 1
-- So claim_status has inconsistent formatting

-- Check city values:
SELECT
    city,
    COUNT(*) AS city_count
FROM raw_claims
GROUP BY BINARY city, city
ORDER BY city_count DESC;
-- Correct ✅
-- City issue found:
-- Pune = 9
-- pune = 1
-- PUNE = 1
-- Mumbai = 3
-- Nashik = 2
-- So city names are not standardized.

-- Missing master mappings
SELECT
    rc.raw_row_id,
    rc.claim_id,
    rc.patient_id,
    pt.patient_id AS matched_patient_id,
    rc.provider_id,
    p.provider_id AS matched_provider_id,
    rc.payer_id,
    py.payer_id AS matched_payer_id
FROM raw_claims rc
LEFT JOIN patients pt
    ON rc.patient_id = pt.patient_id
LEFT JOIN providers p
    ON rc.provider_id = p.provider_id
LEFT JOIN payers py
    ON rc.payer_id = py.payer_id
WHERE pt.patient_id IS NULL
   OR p.provider_id IS NULL
   OR py.payer_id IS NULL;
   
-- Query 10 Result:
-- 3 rows have missing master mappings.
-- raw_row_id 7 / claim_id 1006: provider_id 999 is missing from providers master table.
-- raw_row_id 8 / claim_id 1007: payer_id 399 is missing from payers master table.
-- raw_row_id 9 / claim_id 1008: patient_id 299 is missing from patients master table.
-- This means raw_claims has IDs that do not properly match master data.