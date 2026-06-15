USE healthcare_claims_audit;

-- =====================================================
-- Phase 3: Data Quality Audit
-- Project: Healthcare Claims Data Quality & Provider Risk Analysis
-- Goal: Store suspicious/problem records in claim_quality_issues
-- =====================================================


-- -----------------------------------------------------
-- 1. Create data quality issue table
-- -----------------------------------------------------

DROP TABLE IF EXISTS claim_quality_issues;

CREATE TABLE claim_quality_issues (
    issue_id INT AUTO_INCREMENT PRIMARY KEY,
    raw_row_id INT,
    claim_id INT,
    issue_type VARCHAR(100),
    issue_description VARCHAR(255),
    issue_severity VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- -----------------------------------------------------
-- 2. Insert missing provider mapping issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    cc.raw_row_id,
    cc.claim_id,
    'Missing Provider Mapping' AS issue_type,
    'provider_id exists in clean_claims but not in providers master table' AS issue_description,
    'High' AS issue_severity
FROM clean_claims cc
LEFT JOIN providers p
    ON cc.provider_id = p.provider_id
WHERE p.provider_id IS NULL;


-- -----------------------------------------------------
-- 3. Insert missing patient mapping issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    cc.raw_row_id,
    cc.claim_id,
    'Missing Patient Mapping' AS issue_type,
    'patient_id exists in clean_claims but not in patients master table' AS issue_description,
    'High' AS issue_severity
FROM clean_claims cc
LEFT JOIN patients pt
    ON cc.patient_id = pt.patient_id
WHERE pt.patient_id IS NULL;


-- -----------------------------------------------------
-- 4. Insert missing payer mapping issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    cc.raw_row_id,
    cc.claim_id,
    'Missing Payer Mapping' AS issue_type,
    'payer_id exists in clean_claims but not in payers master table' AS issue_description,
    'High' AS issue_severity
FROM clean_claims cc
LEFT JOIN payers py
    ON cc.payer_id = py.payer_id
WHERE py.payer_id IS NULL;


-- -----------------------------------------------------
-- 5. Insert negative claim amount issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    raw_row_id,
    claim_id,
    'Negative Claim Amount' AS issue_type,
    'claim_amount is less than zero and needs investigation' AS issue_description,
    'High' AS issue_severity
FROM clean_claims
WHERE claim_amount < 0;


-- -----------------------------------------------------
-- 6. Insert invalid processing date issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    raw_row_id,
    claim_id,
    'Invalid Date Logic' AS issue_type,
    'paid_date is earlier than claim_date, causing negative processing_days' AS issue_description,
    'High' AS issue_severity
FROM clean_claims
WHERE processing_days < 0;


-- -----------------------------------------------------
-- 7. Insert denied claims with missing denial reason
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    raw_row_id,
    claim_id,
    'Missing Denial Reason' AS issue_type,
    'claim is denied but denial_reason is blank or NULL' AS issue_description,
    'Medium' AS issue_severity
FROM clean_claims
WHERE claim_status = 'Denied'
  AND denial_reason IS NULL;


-- -----------------------------------------------------
-- 8. Insert paid amount greater than claim amount issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    raw_row_id,
    claim_id,
    'Paid Amount Greater Than Claim Amount' AS issue_type,
    'paid_amount is greater than claim_amount' AS issue_description,
    'High' AS issue_severity
FROM clean_claims
WHERE paid_amount > claim_amount;


-- -----------------------------------------------------
-- 9. Insert duplicate claim ID issues
-- -----------------------------------------------------

INSERT INTO claim_quality_issues
(raw_row_id, claim_id, issue_type, issue_description, issue_severity)
SELECT
    cc.raw_row_id,
    cc.claim_id,
    'Duplicate Claim ID' AS issue_type,
    'claim_id appears more than once in clean_claims' AS issue_description,
    'Medium' AS issue_severity
FROM clean_claims cc
JOIN (
    SELECT
        claim_id
    FROM clean_claims
    GROUP BY claim_id
    HAVING COUNT(*) > 1
) dup
    ON cc.claim_id = dup.claim_id;


-- -----------------------------------------------------
-- 10. View all quality issues
-- -----------------------------------------------------

SELECT *
FROM claim_quality_issues
ORDER BY issue_severity, issue_type, claim_id;


-- -----------------------------------------------------
-- 11. Issue count by issue type
-- -----------------------------------------------------

SELECT
    issue_type,
    issue_severity,
    COUNT(*) AS issue_count
FROM claim_quality_issues
GROUP BY issue_type, issue_severity
ORDER BY issue_count DESC;


-- -----------------------------------------------------
-- 12. Issue count by claim
-- -----------------------------------------------------

SELECT
    claim_id,
    COUNT(*) AS issue_count
FROM claim_quality_issues
GROUP BY claim_id
ORDER BY issue_count DESC;


-- -----------------------------------------------------
-- 13. Claims with quality issue details
-- -----------------------------------------------------

SELECT
    cc.claim_id,
    cc.patient_id,
    cc.provider_id,
    cc.payer_id,
    cc.claim_amount,
    cc.paid_amount,
    cc.claim_status,
    cc.denial_reason,
    cc.claim_date,
    cc.paid_date,
    cc.processing_days,
    qi.issue_type,
    qi.issue_severity
FROM clean_claims cc
JOIN claim_quality_issues qi
    ON cc.claim_id = qi.claim_id
ORDER BY cc.claim_id;


-- -----------------------------------------------------
-- 14. Provider-level issue impact
-- -----------------------------------------------------

SELECT
    cc.provider_id,
    p.provider_name,
    COUNT(qi.issue_id) AS total_quality_issues
FROM clean_claims cc
JOIN claim_quality_issues qi
    ON cc.claim_id = qi.claim_id
LEFT JOIN providers p
    ON cc.provider_id = p.provider_id
GROUP BY cc.provider_id, p.provider_name
ORDER BY total_quality_issues DESC;


-- -----------------------------------------------------
-- 15. Final audit summary
-- -----------------------------------------------------

SELECT
    COUNT(*) AS total_quality_issues,
    SUM(CASE WHEN issue_severity = 'High' THEN 1 ELSE 0 END) AS high_severity_issues,
    SUM(CASE WHEN issue_severity = 'Medium' THEN 1 ELSE 0 END) AS medium_severity_issues
FROM claim_quality_issues;


-- -----------------------------------------------------
-- Phase 3 Results
-- -----------------------------------------------------
-- claim_quality_issues table was created.
-- Missing provider mapping captured: claim_id 1006.
-- Missing payer mapping captured: claim_id 1007.
-- Missing patient mapping captured: claim_id 1008.
-- Invalid date logic captured: claim_id 1009.
-- Negative claim amount captured: claim_id 1010.
-- Paid amount greater than claim amount captured: claim_id 1010.
-- Missing denial reason captured: claim_id 1011.
-- Duplicate claim ID issue count: 0, because duplicates were removed in Phase 2.
-- Total quality issues expected: 7.
-- High severity issues expected: 6.
-- Medium severity issues expected: 1.
-- These records are flagged for audit instead of being deleted blindly.