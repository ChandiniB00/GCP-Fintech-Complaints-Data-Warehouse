CREATE OR REPLACE TABLE `eduskills_fintech_dw.stg_financial_complaints` AS
SELECT
  complaint_id,
  date_received,
  product,
  subproduct,
  issue,
  company_name,
  state,
  submitted_via,
  date_sent_to_company,
  company_response_to_consumer,
  timely_response,
  consumer_disputed
FROM `bigquery-public-data.cfpb_complaints.complaint_database`
WHERE EXTRACT(YEAR FROM date_received) BETWEEN 2021 AND 2023;
