CREATE DATABASE IF NOT EXISTS telco_churn;
USE telco_churn;

CREATE TABLE raw_customers (
  customerID VARCHAR(50) PRIMARY KEY,
  gender VARCHAR(10),
  SeniorCitizen INT,
  Partner VARCHAR(5),
  Dependents VARCHAR(5),
  tenure INT,
  PhoneService VARCHAR(5),
  MultipleLines VARCHAR(50),
  InternetService VARCHAR(50),
  OnlineSecurity VARCHAR(50),
  OnlineBackup VARCHAR(50),
  DeviceProtection VARCHAR(50),
  TechSupport VARCHAR(50),
  StreamingTV VARCHAR(50),
  StreamingMovies VARCHAR(50),
  Contract VARCHAR(50),
  PaperlessBilling VARCHAR(5),
  PaymentMethod VARCHAR(100),
  MonthlyCharges DECIMAL(10,2),
  TotalCharges VARCHAR(50),
  Churn VARCHAR(5)
);

USE telco_churn;
SELECT COUNT(*) FROM raw_customers;
SELECT * FROM raw_customers LIMIT 10;
SET SQL_SAFE_UPDATES = 0;

UPDATE raw_customers
SET TotalCharges = NULL
WHERE TotalCharges = ' ';

ALTER TABLE raw_customers
MODIFY COLUMN TotalCharges DECIMAL(10,2);

SET SQL_SAFE_UPDATES = 1;



CREATE TABLE customers AS
SELECT
  customerID,
  gender,
  COALESCE(SeniorCitizen, 0)                       AS SeniorCitizen,
  COALESCE(Partner, 'No')                         AS Partner,
  COALESCE(Dependents, 'No')                      AS Dependents,
  COALESCE(tenure, 0)                             AS tenure,
  COALESCE(PhoneService, 'No')                    AS PhoneService,
  COALESCE(MultipleLines, 'No')                   AS MultipleLines,
  COALESCE(InternetService, 'No')                 AS InternetService,
  COALESCE(OnlineSecurity, 'No')                  AS OnlineSecurity,
  COALESCE(OnlineBackup, 'No')                    AS OnlineBackup,
  COALESCE(DeviceProtection, 'No')                AS DeviceProtection,
  COALESCE(TechSupport, 'No')                     AS TechSupport,
  COALESCE(StreamingTV, 'No')                     AS StreamingTV,
  COALESCE(StreamingMovies, 'No')                 AS StreamingMovies,
  COALESCE(Contract, 'Month-to-month')            AS Contract,
  COALESCE(PaperlessBilling, 'No')                AS PaperlessBilling,
  COALESCE(PaymentMethod, 'Unknown')              AS PaymentMethod,
  MonthlyCharges,
  CASE WHEN TRIM(TotalCharges) = '' THEN NULL ELSE CAST(REPLACE(TotalCharges,' ','') AS DECIMAL(12,2)) END AS TotalCharges,
  CASE WHEN TRIM(Churn) = 'Yes' THEN 1 ELSE 0 END  AS churn_flag
FROM raw_customers;

SELECT COUNT(*) AS customers_count FROM customers;
SELECT churn_flag, COUNT(*) FROM customers GROUP BY churn_flag;
SELECT COUNT(*) AS missing_totalcharges FROM customers WHERE TotalCharges IS NULL;

-- Block B: feature engineering
DROP TABLE IF EXISTS customer_features;

CREATE TABLE customer_features AS
SELECT
  customerID,
  gender,
  SeniorCitizen,
  Partner,
  Dependents,
  tenure,
  CASE
    WHEN tenure = 0 THEN '0'
    WHEN tenure BETWEEN 1 AND 12 THEN '1-12'
    WHEN tenure BETWEEN 13 AND 24 THEN '13-24'
    WHEN tenure BETWEEN 25 AND 48 THEN '25-48'
    ELSE '49+'
  END AS tenure_bucket,
  PhoneService,
  MultipleLines,
  InternetService,
  OnlineSecurity,
  OnlineBackup,
  DeviceProtection,
  TechSupport,
  StreamingTV,
  StreamingMovies,
  Contract,
  PaperlessBilling,
  PaymentMethod,
  MonthlyCharges,
  TotalCharges,
  churn_flag,
  CASE WHEN InternetService = 'No' THEN 0 ELSE 1 END AS has_internet,
  CASE WHEN MultipleLines = 'Yes' THEN 1 ELSE 0 END AS multiple_lines_flag,
  (CASE WHEN StreamingTV = 'Yes' THEN 1 ELSE 0 END + CASE WHEN StreamingMovies = 'Yes' THEN 1 ELSE 0 END) AS num_streaming_services,
  (CASE WHEN OnlineSecurity = 'Yes' THEN 1 ELSE 0 END + CASE WHEN TechSupport = 'Yes' THEN 1 ELSE 0 END + CASE WHEN DeviceProtection = 'Yes' THEN 1 ELSE 0 END) AS num_premium_features,
  CASE WHEN PaymentMethod LIKE '%automatic%' OR PaymentMethod LIKE '%Auto%' THEN 1 ELSE 0 END AS payment_auto_flag,
  CASE WHEN MonthlyCharges > (SELECT AVG(MonthlyCharges) FROM customers) THEN 1 ELSE 0 END AS high_monthly_flag
FROM customers;

SELECT COUNT(*) AS cf_count FROM customer_features;
SELECT tenure_bucket, COUNT(*) AS cnt, ROUND(AVG(MonthlyCharges),2) AS avg_monthly
FROM customer_features GROUP BY tenure_bucket ORDER BY cnt DESC;

-- Block C: aggregates & cohorts
DROP TABLE IF EXISTS agg_churn_by_contract;
CREATE TABLE agg_churn_by_contract AS
SELECT
  Contract,
  COUNT(*) AS total_customers,
  SUM(churn_flag) AS churners,
  ROUND(SUM(churn_flag)/COUNT(*)*100,2) AS churn_pct,
  ROUND(AVG(MonthlyCharges),2) AS avg_monthly_charges
FROM customer_features
GROUP BY Contract
ORDER BY churn_pct DESC;

DROP TABLE IF EXISTS agg_churn_by_payment;
CREATE TABLE agg_churn_by_payment AS
SELECT
  PaymentMethod,
  COUNT(*) AS total_customers,
  SUM(churn_flag) AS churners,
  ROUND(SUM(churn_flag)/COUNT(*)*100,2) AS churn_pct
FROM customer_features
GROUP BY PaymentMethod
ORDER BY churn_pct DESC;

DROP TABLE IF EXISTS cohort_tenure_contract;
CREATE TABLE cohort_tenure_contract AS
SELECT
  tenure_bucket,
  Contract,
  COUNT(*) AS total_customers,
  SUM(churn_flag) AS churners,
  ROUND(SUM(churn_flag)/COUNT(*)*100,2) AS churn_pct
FROM customer_features
GROUP BY tenure_bucket, Contract
ORDER BY tenure_bucket;

SELECT * FROM agg_churn_by_contract;
SELECT * FROM cohort_tenure_contract LIMIT 20;

-- Block D: top risk candidates
DROP TABLE IF EXISTS top_risk_candidates;
CREATE TABLE top_risk_candidates AS
SELECT
  customerID,
  tenure,
  MonthlyCharges,
  TotalCharges,
  churn_flag,
  num_premium_features,
  num_streaming_services,
  payment_auto_flag,
  high_monthly_flag
FROM customer_features
WHERE tenure <= 12 AND high_monthly_flag = 1
ORDER BY MonthlyCharges DESC;

SELECT COUNT(*) FROM top_risk_candidates;
SELECT * FROM top_risk_candidates LIMIT 20;








