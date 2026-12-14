-- Module 3: Data Transformation & Modernization
-- Deduplicates records, standardizes product categories/strings, and engineers SLA & turnaround flags.

CREATE OR REPLACE TABLE `eduskills_fintech_dw.fact_financial_complaints` AS
WITH deduplicated_records AS (
  SELECT
    *,
    ROW_NUMBER() OVER(PARTITION BY complaint_id ORDER BY date_received) AS rn
  FROM `eduskills_fintech_dw.stg_financial_complaints`
  WHERE complaint_id IS NOT NULL
)
SELECT
  complaint_id,
  DATE(date_received) AS complaint_date,
  EXTRACT(YEAR FROM date_received) AS complaint_year,
  EXTRACT(MONTH FROM date_received) AS complaint_month,
  CASE
    WHEN UPPER(product) LIKE '%CREDIT REPORTING%' THEN 'Credit Reporting & Repair'
    WHEN UPPER(product) LIKE '%DEBT COLLECTION%' THEN 'Debt Collection'
    WHEN UPPER(product) LIKE '%MORTGAGE%' THEN 'Mortgage & Home Loans'
    WHEN UPPER(product) LIKE '%CREDIT CARD%' THEN 'Credit Cards & Prepaid'
    WHEN UPPER(product) LIKE '%CHECKING%' OR UPPER(product) LIKE '%BANK%' THEN 'Checking & Savings Accounts'
    WHEN UPPER(product) LIKE '%STUDENT LOAN%' OR UPPER(product) LIKE '%VEHICLE%' OR UPPER(product) LIKE '%PERSONAL LOAN%' THEN 'Consumer & Student Loans'
    ELSE 'Other Financial Services'
  END AS product_category,
  IFNULL(NULLIF(TRIM(subproduct), ''), 'Not Specified') AS clean_subproduct,
  IFNULL(NULLIF(TRIM(issue), ''), 'General Issue') AS clean_issue,
  UPPER(TRIM(IFNULL(company_name, 'UNKNOWN'))) AS clean_company_name,
  UPPER(TRIM(IFNULL(state, 'NA'))) AS clean_state,
  INITCAP(TRIM(IFNULL(submitted_via, 'Other'))) AS submission_channel,
  DATE_DIFF(DATE(date_sent_to_company), DATE(date_received), DAY) AS routing_turnaround_days,
  IFNULL(company_response_to_consumer, 'Pending') AS resolution_status,
  CASE WHEN timely_response IS TRUE THEN 1 ELSE 0 END AS is_timely_flag,
  CASE WHEN consumer_disputed IS TRUE THEN 1 ELSE 0 END AS is_disputed_flag
FROM deduplicated_records
WHERE rn = 1;
