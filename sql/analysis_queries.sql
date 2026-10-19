-- Churn rate by plan
SELECT plan,
       COUNT(*) AS customers,
       AVG(CASE WHEN churned THEN 1.0 ELSE 0 END) AS churn_rate
FROM customers
GROUP BY plan
ORDER BY churn_rate DESC;
