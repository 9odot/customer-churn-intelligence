-- Core tables for the churn project
CREATE TABLE customers (
    customer_id   VARCHAR(20) PRIMARY KEY,
    signup_date   DATE,
    plan          VARCHAR(50),
    monthly_fee   DECIMAL(10,2),
    churned       BOOLEAN
);
