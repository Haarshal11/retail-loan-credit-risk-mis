# Retail Loan Portfolio & Credit Risk MIS (SQL + Power BI)

## Executive Summary
* **Business Problem:** Audited 32,581 raw retail loan applications to eliminate data anomalies, establish reliable portfolio MIS metrics, isolate high-risk borrower segments, and quantify Exposure at Default (EAD).
* **Key Findings:** Across 29,459 validated loans (**$282.3M** total disbursed), the portfolio exhibits a **22% default rate** and **$70M in EAD** (~25% of total exposure). Default risk is heavily concentrated in two areas: borrowers with a Debt-to-Income (DTI) ratio **>30%** (70%+ default rate) and subprime Loan Grades **D–G**, where Debt Consolidation and Medical loans reach **88%–100%** default rates.
* **Strategic Recommendations:** 
  * Enforce a hard underwriting cutoff or require manual credit review for applicants exceeding **30% DTI**.
  * Introduce collateral requirements or steeper risk-based pricing tiers on **Grades D–G** to offset expected credit losses.
  * Reallocate customer acquisition budgets toward **Grades A–B**, where default rates remain contained between **6% and 21%**.

---

## Tech Stack & Analytical Methods
* **SQL (SQLite):** Data quality auditing, outlier filtering, risk tier bucketing (`CASE WHEN`), multi-level aggregations (`CTEs`), and portfolio concentration ranking (`SUM() OVER()`, `DENSE_RANK()`).
* **Power BI Desktop:** Star-schema data modeling, custom DAX measures (EAD, Default Rate %, Loss Ratio), dynamic slicers, and a 2-page executive dashboard reconciled 100% against SQL query outputs.

---

## Data Quality Audit & Governance (SQL)
Before building KPIs, the raw dataset (`32,581` records) underwent a strict validation pipeline to create the production view (`loans_clean`, `29,459` records):
* **Age Validation:** Removed `5` records with impossible borrower ages (`> 100` years).
* **Employment History Validation:** Removed `2` records with invalid employment tenure (`> 60` years).
* **Rate Integrity:** Excluded `3,116` records (~9.6%) missing interest rate values to prevent downward bias in weighted average yield calculations.

---

## Dashboard Architecture

### Page 1: Lending Operations & Portfolio MIS
*Monitors top-line origination volume (29.5K loans), total capital deployed ($282.3M), Average Ticket Size ($9.58K), portfolio yield (11.01%), loan purpose mix, home ownership breakdown, and grade-level distribution.*

![Lending Operations & Portfolio MIS](dashboard_page1_ops.png)

### Page 2: Credit Risk & Default Analytics
*Evaluates portfolio credit health via Total Defaults (~6K), Default Rate (~22%), Exposure at Default ($70M), Loss % of Portfolio (~25%), DTI risk-band performance, and a Loan Intent × Loan Grade default risk matrix.*

![Credit Risk & Default Analytics](dashboard_page2_risk.png)

---

## Repository Structure
* `credit_risk_analysis.sql` — End-to-end SQL pipeline covering data auditing, cleaning rules, KPI reconciliation, DTI risk bucketing, and window-function risk rankings.
* `dashboard_page1_ops.png` — Page 1: Lending Operations & Portfolio MIS dashboard view.
* `dashboard_page2_risk.png` — Page 2: Credit Risk & Default Analytics dashboard view.
