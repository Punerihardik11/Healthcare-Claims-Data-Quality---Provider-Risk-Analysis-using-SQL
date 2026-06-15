# Phase 2: SQL Data Cleaning

## Project

Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Goal

The goal of Phase 2 was to create a cleaned version of the raw healthcare claims table.

The raw table was kept unchanged. A new table called `clean_claims` was created for analysis.

## Cleaning Steps Performed

* Removed exact duplicate claim rows
* Standardized claim status values
* Standardized city names
* Trimmed text fields
* Converted blank denial reasons to NULL
* Created `processing_days` using `paid_date - claim_date`
* Created a clean table for further analysis

## SQL Concepts Used

* CREATE TABLE AS SELECT
* ROW_NUMBER()
* PARTITION BY
* CASE
* TRIM()
* LOWER()
* DATEDIFF()
* GROUP BY
* HAVING
* UNION ALL

## Key Findings

* Raw table row count: 16
* Clean table row count: 15
* Exact duplicate claim removed: claim_id 1005
* Claim status was standardized to `Paid` and `Denied`
* Lowercase `paid` was converted to `Paid`
* City values were standardized to `Pune`, `Mumbai`, and `Nashik`
* `PUNE`, `pune`, and `pune` were standardized to `Pune`
* Blank denial reasons were converted to NULL
* Negative claim amount still exists:

  * claim_id 1010
  * claim_amount -5000
* Invalid processing days still exists:

  * claim_id 1009
  * processing_days -5

## Analyst Learning

A data analyst should not directly modify or destroy raw data.

The better approach is:

1. Keep raw data unchanged
2. Create a cleaned table
3. Validate row counts
4. Check what changed
5. Flag suspicious business records separately

In this phase, I cleaned safe formatting issues and removed exact duplicates, but I did not blindly delete suspicious business records like negative claim amount or invalid date logic.

Those records should be flagged and handled in a separate data quality audit phase.

## Business Impact

Cleaning helps make provider-level KPIs more reliable.

If duplicates, inconsistent statuses, messy city values, or blank values are not handled, then total claim amount, denial rate, city-wise analysis, provider performance metrics, and risk scores can become incorrect.

## Interview Note

In Phase 2, I created a cleaned healthcare claims table using SQL. I removed exact duplicate rows using `ROW_NUMBER()`, standardized claim status and city values using `CASE`, `LOWER()`, and `TRIM()`, converted blank denial reasons to NULL, and calculated processing days using `DATEDIFF()`.

I also validated raw vs clean row counts to make sure the cleaning process was transparent and safe. Suspicious records like negative claim amount and invalid processing days were kept for audit instead of being deleted blindly.
