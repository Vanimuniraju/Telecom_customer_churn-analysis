create database telecom_cust_churn

select * from customer_data


-- Check total customers and churn rate
SELECT 
    COUNT(*) as total_customers,
    SUM(CASE WHEN Churn = 1 THEN 1 ELSE 0 END) as churned_customers,
    ROUND(SUM(CASE WHEN Churn = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as churn_rate_percent
FROM Customer_data

-- Check data quality
SELECT 
    COUNT(*) as total_rows,
    COUNT(DISTINCT CustomerID) as unique_customers,
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) as missing_ids
FROM customer_data

-- Churn analysis by Senior Citizen status
-- Combined demographic analysis
SELECT 
    gender,
    CASE 
        WHEN SeniorCitizen = 1 THEN 'Senior'
        ELSE 'Non-Senior'
    END as age_category,
    COUNT(*) as total_customers,
    SUM(CASE WHEN Churn = 1 THEN 1 ELSE 0 END) as churned,
    ROUND(SUM(CASE WHEN Churn = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as churn_rate_percent
FROM customer_data
GROUP BY gender, SeniorCitizen
ORDER BY churn_rate_percent DESC


-- Churn by tenure buckets
SELECT 
    CASE 
        WHEN Tenure <= 12 THEN '0-1 year'
        WHEN Tenure BETWEEN 13 AND 24 THEN '1-2 years'
        WHEN Tenure BETWEEN 25 AND 36 THEN '2-3 years'
        ELSE '3+ years'
    END as tenure_bucket,
    COUNT(*) as customers,
    AVG(MonthlyCharges) as avg_monthly_charge,
    ROUND(AVG(CASE WHEN Churn = 1 THEN 1.0 ELSE 0 END) * 100, 2) as churn_rate
FROM customer_data
GROUP BY CASE 
    WHEN Tenure <= 12 THEN '0-1 year'
    WHEN Tenure BETWEEN 13 AND 24 THEN '1-2 years'
    WHEN Tenure BETWEEN 25 AND 36 THEN '2-3 years'
    ELSE '3+ years'
END
ORDER BY churn_rate DESC

-- Impact of contract type on churn
SELECT 
    Contract,
    PaymentMethod,
    COUNT(*) as customers,
    SUM(CASE WHEN Churn = 1 THEN 1 ELSE 0 END) as churned,
    ROUND(AVG(CASE WHEN Churn = 1 THEN 1.0 ELSE 0 END) * 100, 2) as churn_rate,
    ROUND(AVG(MonthlyCharges), 2) as avg_monthly_charge
FROM customer_data
GROUP BY Contract, PaymentMethod
ORDER BY churn_rate DESC

-- RFM-style segmentation for retention targeting
SELECT 
    CustomerID,
    Tenure,
    MonthlyCharges,
    TotalCharges,
    Churn,
    CASE 
        WHEN Tenure > 36 AND MonthlyCharges > 70 THEN 'High Value Loyal'
        WHEN Tenure > 36 AND MonthlyCharges <= 70 THEN 'Long-term Budget'
        WHEN Tenure <= 12 AND MonthlyCharges > 70 THEN 'New High-Spender'
        WHEN Tenure <= 12 AND MonthlyCharges <= 70 THEN 'New Budget'
        ELSE 'Mid-term Customer'
    END as customer_segment
FROM customer_data

-- Calculate revenue at risk from churn
SELECT 
    SUM(CASE WHEN Churn = 1 THEN MonthlyCharges * 12 ELSE 0 END) as annual_revenue_lost,
    SUM(CASE WHEN Churn = 1 THEN TotalCharges ELSE 0 END) as total_value_churned,
    AVG(CASE WHEN Churn = 1 THEN TotalCharges ELSE NULL END) as avg_lifetime_value_lost
FROM customer_data
