-- Reusable views
CREATE VIEW v_churn_by_plan AS
SELECT plan, AVG(CASE WHEN churned THEN 1.0 ELSE 0 END) AS churn_rate
FROM customers
GROUP BY plan;
