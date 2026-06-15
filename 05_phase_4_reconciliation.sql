USE healthcare_claims_audit;

-- =====================================================
-- Phase 4: Reconciliation
-- Project: Healthcare Claims Data Quality & Provider Risk Analysis
-- Goal: Compare raw vs clean data and explain differences
-- =====================================================


-- -----------------------------------------------------
-- 1. Drop old reconciliation report if exists
-- -----------------------------------------------------

DROP TABLE IF EXISTS reconciliation_report;


-- -----------------------------------------------------
-- 2. Create reconciliation report
-- -----------------------------------------------------

CREATE TABLE reconciliation_report AS

SELECT
    'Total Rows' AS metric_name,
    CAST((SELECT COUNT(*) FROM raw_claims) AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT COUNT(*) FROM clean_claims) AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT COUNT(*) FROM clean_claims) - (SELECT COUNT(*) FROM raw_claims) AS DECIMAL(18,2)) AS difference_value,
    'Expected difference because exact duplicate rows were removed during cleaning' AS explanation

UNION ALL

SELECT
    'Unique Claims' AS metric_name,
    CAST((SELECT COUNT(DISTINCT claim_id) FROM raw_claims) AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT COUNT(DISTINCT claim_id) FROM clean_claims) AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT COUNT(DISTINCT claim_id) FROM clean_claims) - (SELECT COUNT(DISTINCT claim_id) FROM raw_claims) AS DECIMAL(18,2)) AS difference_value,
    'Unique claim count should remain stable after removing exact duplicate rows' AS explanation

UNION ALL

SELECT
    'Total Claim Amount' AS metric_name,
    CAST((SELECT SUM(claim_amount) FROM raw_claims) AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT SUM(claim_amount) FROM clean_claims) AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT SUM(claim_amount) FROM clean_claims) - (SELECT SUM(claim_amount) FROM raw_claims) AS DECIMAL(18,2)) AS difference_value,
    'Difference is mainly due to duplicate claim removal; negative amount is still kept for audit' AS explanation

UNION ALL

SELECT
    'Total Paid Amount' AS metric_name,
    CAST((SELECT SUM(paid_amount) FROM raw_claims) AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT SUM(paid_amount) FROM clean_claims) AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT SUM(paid_amount) FROM clean_claims) - (SELECT SUM(paid_amount) FROM raw_claims) AS DECIMAL(18,2)) AS difference_value,
    'Paid amount changed only where duplicate rows were removed' AS explanation

UNION ALL

SELECT
    'Denied Claims' AS metric_name,
    CAST((SELECT COUNT(*) FROM raw_claims WHERE LOWER(TRIM(claim_status)) = 'denied') AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT COUNT(*) FROM clean_claims WHERE claim_status = 'Denied') AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT COUNT(*) FROM clean_claims WHERE claim_status = 'Denied') -
         (SELECT COUNT(*) FROM raw_claims WHERE LOWER(TRIM(claim_status)) = 'denied') AS DECIMAL(18,2)) AS difference_value,
    'Denied count may reduce if duplicate denied rows were removed' AS explanation

UNION ALL

SELECT
    'Paid Claims' AS metric_name,
    CAST((SELECT COUNT(*) FROM raw_claims WHERE LOWER(TRIM(claim_status)) = 'paid') AS DECIMAL(18,2)) AS raw_value,
    CAST((SELECT COUNT(*) FROM clean_claims WHERE claim_status = 'Paid') AS DECIMAL(18,2)) AS clean_value,
    CAST((SELECT COUNT(*) FROM clean_claims WHERE claim_status = 'Paid') -
         (SELECT COUNT(*) FROM raw_claims WHERE LOWER(TRIM(claim_status)) = 'paid') AS DECIMAL(18,2)) AS difference_value,
    'Paid status was standardized from values like paid to Paid' AS explanation

UNION ALL

SELECT
    'Total Quality Issues Flagged' AS metric_name,
    NULL AS raw_value,
    CAST((SELECT COUNT(*) FROM claim_quality_issues) AS DECIMAL(18,2)) AS clean_value,
    NULL AS difference_value,
    'Total suspicious records flagged during data quality audit' AS explanation

UNION ALL

SELECT
    'High Severity Quality Issues' AS metric_name,
    NULL AS raw_value,
    CAST((SELECT COUNT(*) FROM claim_quality_issues WHERE issue_severity = 'High') AS DECIMAL(18,2)) AS clean_value,
    NULL AS difference_value,
    'High severity issues may affect provider, payer, amount, or processing analysis' AS explanation

UNION ALL

SELECT
    'Medium Severity Quality Issues' AS metric_name,
    NULL AS raw_value,
    CAST((SELECT COUNT(*) FROM claim_quality_issues WHERE issue_severity = 'Medium') AS DECIMAL(18,2)) AS clean_value,
    NULL AS difference_value,
    'Medium severity issues need review but may not fully block analysis' AS explanation;


-- -----------------------------------------------------
-- 3. View reconciliation report
-- -----------------------------------------------------

SELECT *
FROM reconciliation_report;


-- -----------------------------------------------------
-- 4. Check exact duplicate rows removed from raw data
-- -----------------------------------------------------

SELECT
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
    city,
    COUNT(*) AS duplicate_count
FROM raw_claims
GROUP BY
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
HAVING COUNT(*) > 1;


-- -----------------------------------------------------
-- 5. Raw vs clean claim status comparison
-- -----------------------------------------------------

SELECT
    'raw_claims' AS source_table,
    LOWER(TRIM(claim_status)) AS claim_status,
    COUNT(*) AS row_count
FROM raw_claims
GROUP BY LOWER(TRIM(claim_status))

UNION ALL

SELECT
    'clean_claims' AS source_table,
    claim_status,
    COUNT(*) AS row_count
FROM clean_claims
GROUP BY claim_status;


-- -----------------------------------------------------
-- 6. Raw vs clean city comparison
-- -----------------------------------------------------

SELECT
    'raw_claims' AS source_table,
    city,
    COUNT(*) AS row_count
FROM raw_claims
GROUP BY city

UNION ALL

SELECT
    'clean_claims' AS source_table,
    city,
    COUNT(*) AS row_count
FROM clean_claims
GROUP BY city;


-- -----------------------------------------------------
-- 7. Quality issue count by type
-- -----------------------------------------------------

SELECT
    issue_type,
    issue_severity,
    COUNT(*) AS issue_count
FROM claim_quality_issues
GROUP BY issue_type, issue_severity
ORDER BY issue_count DESC;


-- -----------------------------------------------------
-- 8. Claims that are clean but still need business review
-- -----------------------------------------------------

SELECT
    cc.claim_id,
    cc.provider_id,
    cc.payer_id,
    cc.claim_amount,
    cc.paid_amount,
    cc.claim_status,
    cc.processing_days,
    qi.issue_type,
    qi.issue_severity
FROM clean_claims cc
JOIN claim_quality_issues qi
    ON cc.claim_id = qi.claim_id
ORDER BY cc.claim_id;


-- -----------------------------------------------------
-- 9. Provider impact from quality issues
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
-- 10. Final reconciliation conclusion
-- -----------------------------------------------------

SELECT
    CASE
        WHEN (SELECT COUNT(*) FROM claim_quality_issues WHERE issue_severity = 'High') > 0
        THEN 'Data can be used for controlled EDA, but high severity issues must be disclosed.'
        ELSE 'Data is ready for EDA.'
    END AS reconciliation_conclusion;