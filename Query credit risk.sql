-- Check for impossible values and NULLs
SELECT 
    COUNT(*) AS total_rows,
    SUM(CASE WHEN person_age > 100 THEN 1 ELSE 0 END) AS invalid_age,
    SUM(CASE WHEN person_emp_length > 60 THEN 1 ELSE 0 END) AS invalid_emp_length,
    SUM(CASE WHEN loan_int_rate IS NULL THEN 1 ELSE 0 END) AS missing_int_rate
FROM loans_raw;

--Clean table
	CREATE TABLE loans_clean AS
SELECT *
FROM loans_raw
WHERE person_age <= 100
  AND (person_emp_length <= 60 OR person_emp_length IS NULL)
  AND loan_int_rate IS NOT NULL;
  
--Executive Portfolio Snapshot (MIS Layer)

SELECT 
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_disbursed,
    ROUND(AVG(loan_amnt), 2) AS avg_ticket_size,
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate,
    SUM(loan_status) AS total_defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(*), 2) AS default_rate_pct,
    SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) AS exposure_at_default
FROM loans_clean; 

--Risk Segmentation by Loan Grade (Credit Risk Layer)

SELECT
    loan_grade,
	COUNT(*) AS total_loans,
	SUM(loan_amnt) AS total_disbursed,
	ROUND(AVG(loan_int_rate),2) AS avg_rate,
	ROUND(100.0 * SUM(loan_status) / COUNT(*),2) AS default_rate_pct,
	SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) AS default_amount
FROM loans_clean
GROUP BY loan_grade
ORDER BY loan_grade;

--Debt-to-Income (DTI) Bucketing

SELECT
    CASE
	   WHEN loan_percent_income <0.15 THEN '1. Low Risk (<15%)'
	   WHEN loan_percent_income BETWEEN 0.15 AND 0.30 THEN '2. Moderate (15%-30%)'
	   WHEN loan_percent_income BETWEEN 0.31 AND 0.45 THEN '3. High (31%-45%)'
       ELSE '4. Critical (>45%)'
	END AS dti_risk_band,
	ROUND(100.0 * SUM(loan_status) / COUNT(*),2) AS default_rate_pct,
	SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) AS exposure_at_default
FROM loans_clean
GROUP BY dti_risk_band
ORDER BY dti_risk_band;

--Portfolio Concentration & Ranking

WITH intent_summary AS (
    SELECT 
        loan_intent,
        COUNT(*) AS total_loans,
        SUM(loan_amnt) AS total_disbursed,
        SUM(loan_status) AS total_defaults,
        SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) AS default_amount
    FROM loans_clean
    GROUP BY loan_intent
)
SELECT 
    loan_intent,
    total_loans,
    ROUND(100.0 * total_defaults / total_loans, 2) AS default_rate_pct,
    default_amount,
    ROUND(100.0 * default_amount / SUM(default_amount) OVER(), 2) AS pct_of_total_loss,
    DENSE_RANK() OVER(ORDER BY (1.0 * total_defaults / total_loans) DESC) AS risk_rank
FROM intent_summary
ORDER BY risk_rank;