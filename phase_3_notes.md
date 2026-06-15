# Phase 3: Data Quality Audit

## Project

Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Goal

The goal of Phase 3 was to identify and store data-quality issues from the cleaned claims table.

In Phase 2, safe formatting and duplicate-cleaning steps were completed.

In Phase 3, suspicious business records were flagged in a separate audit table called `claim_quality_issues`.

## Data Quality Issues Checked

* Missing provider mapping
* Missing patient mapping
* Missing payer mapping
* Negative claim amount
* Invalid date logic
* Denied claims with missing denial reason
* Paid amount greater than claim amount
* Duplicate claim IDs

## SQL Concepts Used

* LEFT JOIN
* IS NULL
* INSERT INTO SELECT
* CASE
* GROUP BY
* HAVING
* JOIN
* Data quality audit table

## Key Findings

* Total quality issues found: 7
* High severity issues found: 6
* Medium severity issues found: 1
* Missing provider mapping found for claim_id 1006
* Missing payer mapping found for claim_id 1007
* Missing patient mapping found for claim_id 1008
* Invalid date logic found for claim_id 1009
* Negative claim amount found for claim_id 1010
* Paid amount greater than claim amount found for claim_id 1010
* Missing denial reason found for claim_id 1011
* No duplicate claim IDs remained in clean_claims after Phase 2

## Key Learning

A data analyst should not blindly delete suspicious records.

The better approach is to flag records in a separate data-quality issue table so that the business or data team can review them.

## Business Impact

If data-quality issues are ignored, provider-level KPIs can become incorrect.

Examples:

* Missing provider mapping affects provider analysis.
* Missing payer mapping affects payer denial analysis.
* Negative claim amount affects total billed amount.
* Invalid paid dates affect processing delay metrics.
* Missing denial reasons affect denial analysis.
* Paid amount greater than claim amount affects payment accuracy checks.

## Analyst Thinking

In real analyst work, data cleaning and data-quality auditing are different.

Cleaning fixes safe formatting issues.

Auditing identifies suspicious records that need business review.

In this phase, I did not delete risky records. I stored them in an audit table so they can be reviewed separately before final analysis.

## Interview Note

In Phase 3, I created a SQL-based data quality audit table to capture suspicious healthcare claim records. I flagged missing provider, patient, and payer mappings, negative claim amounts, invalid date logic, denied claims without denial reasons, paid amount greater than claim amount, and duplicate claim IDs. This helped separate clean reporting data from records that require business investigation.
