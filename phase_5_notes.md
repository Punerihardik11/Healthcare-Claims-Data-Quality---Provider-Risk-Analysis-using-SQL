# Phase 5: Exploratory Data Analysis in SQL

## Project

Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Goal

The goal of Phase 5 was to perform exploratory data analysis on the cleaned healthcare claims dataset.

EDA was done after data profiling, cleaning, data quality audit, and reconciliation.

## Important Approach

For controlled EDA, I created an `eda_base_claims` table.

This table excludes claims with high severity quality issues so that business KPIs are not distorted by clearly problematic records.

## What I Analyzed

- Overall claim KPIs
- Provider-level claim amount and denial rate
- Payer-level denial behavior
- City-wise average claim amount
- Claim-type-wise cost patterns
- Monthly claim trends
- Top costly claims
- Claims with longest processing time
- Provider ranking using window functions
- Providers above overall average claim amount
- Payers above overall denial rate

## SQL Concepts Used

- CREATE TABLE AS SELECT
- JOIN
- GROUP BY
- ORDER BY
- CASE
- DATE_FORMAT()
- SUM()
- AVG()
- COUNT()
- NULLIF()
- RANK()
- Window functions
- CROSS JOIN
- Subqueries

## Key Business Questions Answered

- Which providers have the highest total claim amount?
- Which providers have the highest average claim amount?
- Which payers have the highest denial rate?
- Which cities have higher average claim amounts?
- Which claim types are most expensive?
- What is the monthly claim trend?
- Which claims are the most costly?
- Which claims took longest to process?
- Which providers rank highest by cost, denial rate, and processing delay?

## Analyst Learning

EDA is not just running GROUP BY queries.

EDA means using SQL to understand business patterns, detect unusual behavior, compare segments, and prepare questions for deeper investigation.

In this project, EDA helped identify provider, payer, city, claim type, and monthly patterns.

## Business Impact

The EDA outputs can help an insurance or healthcare company identify:

- High-cost providers
- Payers with high denial behavior
- Expensive claim types
- Processing delay issues
- Monthly cost spikes
- Providers that may need audit review

## Important Note

The EDA was performed after excluding high severity quality issues.

This makes the analysis more reliable while still disclosing that some records were removed from EDA due to quality concerns.

## Interview Note

In Phase 5, I performed SQL-based EDA on cleaned healthcare claims data. I analyzed provider-level cost, payer denial rates, city-wise claim amounts, claim-type trends, monthly claim trends, top costly claims, and processing delays. I also used window functions to rank providers by claim amount, denial rate, and processing delay. This helped convert cleaned claims data into business insights for provider risk investigation.