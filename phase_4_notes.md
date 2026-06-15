# Phase 4: Reconciliation

## Project

Healthcare Claims Data Quality & Provider Risk Analysis using SQL

## Goal

The goal of Phase 4 was to reconcile raw data, cleaned data, and quality audit results.

Reconciliation means checking whether the changes made during cleaning are explainable and whether business totals can be trusted.

## What I Reconciled

- Raw row count vs clean row count
- Raw unique claims vs clean unique claims
- Raw total claim amount vs clean total claim amount
- Raw total paid amount vs clean total paid amount
- Raw denied claims vs clean denied claims
- Raw paid claims vs clean paid claims
- Quality issues flagged during audit
- High severity and medium severity issue counts

## SQL Concepts Used

- CREATE TABLE AS SELECT
- UNION ALL
- COUNT()
- COUNT DISTINCT
- SUM()
- GROUP BY
- HAVING
- JOIN
- CASE
- Subqueries

## Key Findings

- Clean table row count is lower than raw table row count because exact duplicate rows were removed.
- Unique claim count should remain stable after duplicate removal.
- Total claim amount and total paid amount changed because duplicate rows were removed.
- Claim status values were standardized before reconciliation.
- Quality issues were not deleted; they were flagged separately in `claim_quality_issues`.
- High severity issues still need business review before final reporting.

## Analyst Learning

Cleaning is not enough by itself.

A data analyst must also reconcile the data after cleaning to prove that row count changes, amount changes, and status changes are explainable.

This creates trust in the final dataset before EDA or dashboarding.

## Business Impact

If reconciliation is skipped, dashboards may show incorrect totals without anyone knowing why.

For example:

- Duplicate rows can inflate total claim amount.
- Missing provider mappings can break provider-level reporting.
- Invalid dates can distort processing delay.
- Negative claim amounts can affect financial KPIs.

## Reconciliation Conclusion

The dataset is cleaner than the raw table, but high severity quality issues are still present.

The data can be used for controlled EDA, but quality issues must be disclosed and considered while interpreting provider-level KPIs.

## Interview Note

In Phase 4, I reconciled raw claims data against the cleaned claims table and the quality audit table. I compared row counts, unique claims, claim amounts, paid amounts, claim statuses, and quality issue counts. This helped verify that cleaning changes were explainable and that remaining business issues were clearly flagged before EDA.