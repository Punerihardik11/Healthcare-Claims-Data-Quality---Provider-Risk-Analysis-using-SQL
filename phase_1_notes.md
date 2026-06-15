# Phase 1: Data Profiling

## Project

Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Goal

The goal of Phase 1 was to inspect raw healthcare claims data before cleaning or analysis.

## What I Checked

- Total raw rows
- Unique claim IDs
- Duplicate claims
- Missing or blank values
- Claim amount range
- Date range
- Invalid date logic
- Claim status values
- City value inconsistencies
- Missing patient, provider, and payer mappings

## Key Findings

- Total raw rows: 16
- Unique claims: 15
- Duplicate claim found: claim_id 1005
- Negative claim amount found: -5000
- Invalid date logic found in claim_id 1009
- Claim status has inconsistent formatting: Paid, Denied, paid
- City values are not standardized: Pune, pune, PUNE
- 3 rows have missing master mappings:
  - claim_id 1006 has missing provider_id 999
  - claim_id 1007 has missing payer_id 399
  - claim_id 1008 has missing patient_id 299
- 10 rows have blank or NULL denial reasons

## Analyst Learning

Raw data should not be trusted directly for analysis or dashboards.

Before EDA, an analyst must profile the data, identify quality issues, and understand what needs to be cleaned.

## Business Impact

If these issues are not fixed, provider-level KPIs such as total claim amount, denial rate, average claim amount, and processing delay can become incorrect.

## Interview Note

In Phase 1, I profiled raw healthcare claims data using SQL to identify duplicates, missing values, invalid dates, inconsistent categories, negative claim amounts, and missing master data mappings. This helped determine whether the dataset was ready for cleaning and further analysis.