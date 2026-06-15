USE healthcare_claims_audit;

-- =====================================================
-- Phase 5: Exploratory Data Analysis in SQL
-- Project: Healthcare Claims Data Quality & Provider Risk Analysis
-- Goal: Use SQL to understand claim patterns, provider behavior,
-- payer denial behavior, monthly trends, and high-cost claims.
-- =====================================================


-- -----------------------------------------------------
-- 1. Drop old EDA tables if they exist
-- -----------------------------------------------------

DROP TABLE IF EXISTS eda_base_claims;
DROP TABLE IF EXISTS eda_overall_kpis;
DROP TABLE IF EXISTS eda_provider_summary;
DROP TABLE IF EXISTS eda_payer_summary;
DROP TABLE IF EXISTS eda_city_summary;
DROP TABLE IF EXISTS eda_claim_type_summary;
DROP TABLE IF EXISTS eda_monthly_trend;
DROP TABLE IF EXISTS eda_top_costly_claims;
DROP TABLE IF EXISTS eda_long_processing_claims;
DROP TABLE IF EXISTS eda_provider_ranking;


-- -----------------------------------------------------
-- 2. Create EDA base table
-- Exclude high severity quality issues for controlled EDA
-- -----------------------------------------------------

CREATE TABLE eda_base_claims AS
SELECT
    cc.*
FROM clean_claims cc
WHERE NOT EXISTS (
    SELECT 1
    FROM claim_quality_issues qi
    WHERE qi.claim_id = cc.claim_id
      AND qi.issue_severity = 'High'
);


-- -----------------------------------------------------
-- 3. Check EDA data coverage
-- -----------------------------------------------------

SELECT
    'clean_claims' AS table_name,
    COUNT(*) AS row_count
FROM clean_claims

UNION ALL

SELECT
    'eda_base_claims' AS table_name,
    COUNT(*) AS row_count
FROM eda_base_claims;


-- -----------------------------------------------------
-- 4. Overall KPI summary
-- -----------------------------------------------------

CREATE TABLE eda_overall_kpis AS
SELECT
    COUNT(*) AS total_claims,
    COUNT(DISTINCT claim_id) AS unique_claims,
    SUM(claim_amount) AS total_claim_amount,
    SUM(paid_amount) AS total_paid_amount,
    ROUND(AVG(claim_amount), 2) AS avg_claim_amount,
    ROUND(AVG(processing_days), 2) AS avg_processing_days,
    SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent
FROM eda_base_claims;

SELECT *
FROM eda_overall_kpis;


-- -----------------------------------------------------
-- 5. Provider-level EDA summary
-- -----------------------------------------------------

CREATE TABLE eda_provider_summary AS
SELECT
    ebc.provider_id,
    p.provider_name,
    p.provider_city,
    p.specialty,
    p.provider_type,

    COUNT(*) AS total_claims,
    SUM(ebc.claim_amount) AS total_claim_amount,
    SUM(ebc.paid_amount) AS total_paid_amount,
    ROUND(AVG(ebc.claim_amount), 2) AS avg_claim_amount,
    ROUND(AVG(ebc.processing_days), 2) AS avg_processing_days,

    SUM(CASE WHEN ebc.claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN ebc.claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent

FROM eda_base_claims ebc
JOIN providers p
    ON ebc.provider_id = p.provider_id
GROUP BY
    ebc.provider_id,
    p.provider_name,
    p.provider_city,
    p.specialty,
    p.provider_type;

SELECT *
FROM eda_provider_summary
ORDER BY total_claim_amount DESC;


-- -----------------------------------------------------
-- 6. Payer-level denial and payment analysis
-- -----------------------------------------------------

CREATE TABLE eda_payer_summary AS
SELECT
    ebc.payer_id,
    py.payer_name,
    py.payer_type,

    COUNT(*) AS total_claims,
    SUM(ebc.claim_amount) AS total_claim_amount,
    SUM(ebc.paid_amount) AS total_paid_amount,

    SUM(CASE WHEN ebc.claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN ebc.claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent,

    ROUND(AVG(ebc.processing_days), 2) AS avg_processing_days

FROM eda_base_claims ebc
JOIN payers py
    ON ebc.payer_id = py.payer_id
GROUP BY
    ebc.payer_id,
    py.payer_name,
    py.payer_type;

SELECT *
FROM eda_payer_summary
ORDER BY denial_rate_percent DESC;


-- -----------------------------------------------------
-- 7. City-level claim analysis
-- -----------------------------------------------------

CREATE TABLE eda_city_summary AS
SELECT
    city,
    COUNT(*) AS total_claims,
    SUM(claim_amount) AS total_claim_amount,
    ROUND(AVG(claim_amount), 2) AS avg_claim_amount,
    SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent
FROM eda_base_claims
GROUP BY city;

SELECT *
FROM eda_city_summary
ORDER BY avg_claim_amount DESC;


-- -----------------------------------------------------
-- 8. Claim type analysis
-- -----------------------------------------------------

CREATE TABLE eda_claim_type_summary AS
SELECT
    claim_type,
    COUNT(*) AS total_claims,
    SUM(claim_amount) AS total_claim_amount,
    ROUND(AVG(claim_amount), 2) AS avg_claim_amount,
    SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent
FROM eda_base_claims
GROUP BY claim_type;

SELECT *
FROM eda_claim_type_summary
ORDER BY avg_claim_amount DESC;


-- -----------------------------------------------------
-- 9. Monthly claim trend
-- -----------------------------------------------------

CREATE TABLE eda_monthly_trend AS
SELECT
    DATE_FORMAT(claim_date, '%Y-%m') AS claim_month,
    COUNT(*) AS total_claims,
    SUM(claim_amount) AS total_claim_amount,
    SUM(paid_amount) AS total_paid_amount,
    ROUND(AVG(claim_amount), 2) AS avg_claim_amount,
    SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) AS denied_claims,
    ROUND(
        SUM(CASE WHEN claim_status = 'Denied' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS denial_rate_percent
FROM eda_base_claims
GROUP BY DATE_FORMAT(claim_date, '%Y-%m')
ORDER BY claim_month;

SELECT *
FROM eda_monthly_trend;


-- -----------------------------------------------------
-- 10. Top costly claims
-- -----------------------------------------------------

CREATE TABLE eda_top_costly_claims AS
SELECT
    ebc.claim_id,
    ebc.patient_id,
    ebc.provider_id,
    p.provider_name,
    ebc.payer_id,
    py.payer_name,
    ebc.claim_type,
    ebc.claim_amount,
    ebc.paid_amount,
    ebc.claim_status,
    ebc.claim_date
FROM eda_base_claims ebc
JOIN providers p
    ON ebc.provider_id = p.provider_id
JOIN payers py
    ON ebc.payer_id = py.payer_id
ORDER BY ebc.claim_amount DESC
LIMIT 10;

SELECT *
FROM eda_top_costly_claims;


-- -----------------------------------------------------
-- 11. Claims with longest processing time
-- -----------------------------------------------------

CREATE TABLE eda_long_processing_claims AS
SELECT
    ebc.claim_id,
    ebc.provider_id,
    p.provider_name,
    ebc.payer_id,
    py.payer_name,
    ebc.claim_amount,
    ebc.claim_status,
    ebc.claim_date,
    ebc.paid_date,
    ebc.processing_days
FROM eda_base_claims ebc
JOIN providers p
    ON ebc.provider_id = p.provider_id
JOIN payers py
    ON ebc.payer_id = py.payer_id
WHERE ebc.processing_days IS NOT NULL
ORDER BY ebc.processing_days DESC
LIMIT 10;

SELECT *
FROM eda_long_processing_claims;


-- -----------------------------------------------------
-- 12. Provider ranking using window functions
-- -----------------------------------------------------

CREATE TABLE eda_provider_ranking AS
SELECT
    provider_id,
    provider_name,
    provider_city,
    specialty,
    total_claims,
    total_claim_amount,
    avg_claim_amount,
    denial_rate_percent,
    avg_processing_days,

    RANK() OVER (ORDER BY total_claim_amount DESC) AS total_claim_amount_rank,
    RANK() OVER (ORDER BY avg_claim_amount DESC) AS avg_claim_amount_rank,
    RANK() OVER (ORDER BY denial_rate_percent DESC) AS denial_rate_rank,
    RANK() OVER (ORDER BY avg_processing_days DESC) AS processing_delay_rank

FROM eda_provider_summary;

SELECT *
FROM eda_provider_ranking
ORDER BY total_claim_amount_rank;


-- -----------------------------------------------------
-- 13. Providers above overall average claim amount
-- -----------------------------------------------------

SELECT
    eps.provider_id,
    eps.provider_name,
    eps.avg_claim_amount,
    overall.avg_claim_amount AS overall_avg_claim_amount
FROM eda_provider_summary eps
CROSS JOIN eda_overall_kpis overall
WHERE eps.avg_claim_amount > overall.avg_claim_amount
ORDER BY eps.avg_claim_amount DESC;


-- -----------------------------------------------------
-- 14. Payers above overall denial rate
-- -----------------------------------------------------

SELECT
    eps.payer_id,
    eps.payer_name,
    eps.denial_rate_percent,
    overall.denial_rate_percent AS overall_denial_rate_percent
FROM eda_payer_summary eps
CROSS JOIN eda_overall_kpis overall
WHERE eps.denial_rate_percent > overall.denial_rate_percent
ORDER BY eps.denial_rate_percent DESC;


-- -----------------------------------------------------
-- 15. EDA final summary output
-- -----------------------------------------------------

SELECT
    'EDA completed using cleaned and quality-controlled claims data' AS eda_status,
    (SELECT COUNT(*) FROM eda_base_claims) AS total_rows_used_for_eda,
    (SELECT COUNT(*) FROM clean_claims) AS total_clean_rows,
    (SELECT COUNT(*) FROM claim_quality_issues WHERE issue_severity = 'High') AS high_severity_rows_disclosed;