# Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Project Objective

This SQL-only project simulates real healthcare claims analyst work.

The goal is to profile raw healthcare claims data, identify data quality issues, clean the dataset, validate metrics, and analyze provider-level risk.

## Phase 1: Data Profiling

In Phase 1, I inspected the raw claims dataset before cleaning.

I checked:

- Total rows and unique claims
- Duplicate claim IDs
- Missing or blank values
- Invalid dates
- Negative claim amounts
- Inconsistent claim status and city values
- Missing provider, patient, and payer mappings

## Why this matters

Dashboards and business decisions should not be built directly on messy raw data.

If duplicate claims, invalid dates, or missing mappings are ignored, KPIs like total claim amount, denial rate, provider risk score, and monthly trends can become incorrect.