use TelcoChurnDB

-- how many females and how many males ?
select count(*) as total_customers , Gender from Customer group by Gender;

-- how many customers is a senior citizens ?
select count(*) as total_senior_customers , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage
from Customer 
where Senior_Citizen=1 ;

-- how many customers has a partner ?
select count(*) as total_customers_with_partner , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage
from Customer 
where Partner=1;

-- how many customers have a dependent ?
select count(*) as total_customers_with_dependent , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage
from Customer 
where Dependents=1;

--what is the average tenure by gender ?
select c.Gender, cast(avg(s.Tenure_Months*1.0) as decimal(5,2)) as avg_month_tenure 
from Customer c , Service s 
where c.CustomerID=s.CustomerID
group by c.Gender ;

-- which 10 cities have the most customers?
select top 10 l.City, count(*) as total_customers, cast(count(*) * 100.0 / (select count(*) from Customer) as decimal(5,2)) as Percentage
from Customer c , Location l 
where c.Zip_Code = l.Zip_Code
group by l.City
order by total_customers desc;

-- how are customers split by contract ?
select count(*) as total_customers , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage ,Contract 
from Service 
group by Contract order by total_customers desc;

-- how are customers split by phone service ?
select case when Phone_Service=1 then 'Yes' else 'No' end as Phone_Service ,
count(*) as total_customers , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage
from Service 
group by Phone_Service;

-- how do internet service and contract connect ? shows features overlap 
select count(*) as total_customers ,Contract, Internet_Service 
from Service 
group by Contract, Internet_Service order by total_customers desc;

-- how many customers use added values ? shows which add-ons are common or rare
select count(*) as total_customers , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage , Added_Value_count 
from (
      select CustomerID ,  ( 
            case when Online_Security   = 'Yes' then 1 else 0 end
          + case when Online_Backup     = 'Yes' then 1 else 0 end
          + case when Device_Protection = 'Yes' then 1 else 0 end
          + case when Tech_Support      = 'Yes' then 1 else 0 end
          + case when Streaming_TV      = 'Yes' then 1 else 0 end
          + case when Streaming_Movies  = 'Yes' then 1 else 0 end ) as Added_Value_count from ValueAdded ) as added 
group by Added_Value_count
order by total_customers desc; 

-- what is the avg tenure by contract type ? Longer contracts go with much longer tenure, so Contract and Tenure_Months carry overlapping information
select Contract, count(*) as Total_Customers, cast(avg(Tenure_Months * 1.0) as decimal(5,2)) as Avg_Tenure_Months
from Service
group by Contract
order by Avg_Tenure_Months desc;

-- how are customers split on payments methods ?
select count(*) total_customers , Payment_Method from Payment 
group by Payment_Method
order by total_customers desc ;

-- what is max , min and avg monthly charges ? what is total revenue ?
select min(Monthly_Charges) as min_monthly_charges ,max(Monthly_Charges) as max_monthly_charges, avg(Monthly_Charges) as avg_monthly_charges 
from Payment ;
select sum(Total_Charges) as total_revenue from Payment; 

-- what do customers pay on avg by contract type and internet service ?
select avg(p.Monthly_Charges) as avg_paid , s.Contract from Payment p , Service s 
where p.CustomerID = s.CustomerID
group by s.Contract;

select avg(p.Monthly_Charges) as avg_paid , s.Internet_Service from Payment p , Service s 
where p.CustomerID = s.CustomerID
group by s.Internet_Service;

-- how many customers use Tech support ?
select Tech_Support, count(*) as total_customers , cast(count(*)*100.0/(select count(*) from Customer) as decimal(5,2)) as Percentage
from ValueAdded 
group by Tech_Support
order by total_customers desc; 

-- How does Tech Support vary by internet service?
select  s.Internet_Service , v.Tech_Support , count(*) as total_customers 
from Service s , ValueAdded v 
where s.CustomerID=v.CustomerID 
group by s.Internet_Service , v.Tech_Support
order by s.Internet_Service , v.Tech_Support;

-- Do customers with Tech Support stay longer and pay more?
select v.Tech_Support , cast(avg(s.Tenure_Months * 1.0) as decimal(5,2)) as Avg_Tenure_Months,
       cast(avg(p.Monthly_Charges) as decimal(5,2)) as Avg_Monthly_Charges 
from ValueAdded v , Service s , Payment p 
where s.customerID=v.CustomerID and v.CustomerID=p.CustomerID
group by v.Tech_Support
order by Avg_Tenure_Months desc;

--how many customers have a tenure of 0 months ?
select count(*) as Customers_With_Zero_Tenure
from Service
where Tenure_Months = 0;

--how many customers have a missing Total_Charges value?
select count(*) as Customers_Missing_Total_Charges
from Payment
where Total_Charges is null;

--are the customers with missing Total_Charges exactly the tenure-0 customers?
select count(*) as Missing_Total_Charges_And_Zero_Tenure
from Payment p ,Service s 
where p.CustomerID = s.CustomerID and p.Total_Charges is null and s.Tenure_Months = 0;

--Understand the overall churn rate 1
SELECT
    COUNT(*) AS Total_Customers,
    SUM(Churn_Value) AS Churned_Customers,
    COUNT(*) - SUM(Churn_Value) AS Retained_Customers,
    CAST(
        SUM(Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Overall_Churn_Rate
FROM ChurnOutcome;

--Churn rate by contract
--Are customers with month-to-month contracts more likely to leave than customers with longer contracts? 2
SELECT
    s.Contract,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM Service s
JOIN ChurnOutcome co
    ON s.CustomerID = co.CustomerID
GROUP BY s.Contract
ORDER BY Churn_Rate DESC;
--Churn Rate by Tenure
--Are new customers more likely to leave than customers who have been with the company for a long time? 3
SELECT
    CASE
        WHEN s.Tenure_Months <= 12 THEN '0-12 Months'
        WHEN s.Tenure_Months <= 24 THEN '13-24 Months'
        WHEN s.Tenure_Months <= 48 THEN '25-48 Months'
        ELSE '49+ Months'
    END AS Tenure_Group,

    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,

    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate

FROM Service s
JOIN ChurnOutcome co
    ON s.CustomerID = co.CustomerID

GROUP BY
    CASE
        WHEN s.Tenure_Months <= 12 THEN '0-12 Months'
        WHEN s.Tenure_Months <= 24 THEN '13-24 Months'
        WHEN s.Tenure_Months <= 48 THEN '25-48 Months'
        ELSE '49+ Months'
    END

ORDER BY MIN(s.Tenure_Months);
--Churn by Payment Method
--Does the payment method have a relationship with customer churn? 4
SELECT
    p.Payment_Method,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,

    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate

FROM Payment p
JOIN ChurnOutcome co
    ON p.CustomerID = co.CustomerID

GROUP BY p.Payment_Method
ORDER BY Churn_Rate DESC;
--Churn by Monthly Charges
--Are customers who pay higher monthly charges more likely to leave? 4
SELECT
    CASE
        WHEN p.Monthly_Charges < 35 THEN 'Below $35'
        WHEN p.Monthly_Charges < 70 THEN '$35 - $69'
        WHEN p.Monthly_Charges < 100 THEN '$70 - $99'
        ELSE '$100 and above'
    END AS Charges_Group,

    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,

    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate

FROM Payment p
JOIN ChurnOutcome co
    ON p.CustomerID = co.CustomerID

GROUP BY
    CASE
        WHEN p.Monthly_Charges < 35 THEN 'Below $35'
        WHEN p.Monthly_Charges < 70 THEN '$35 - $69'
        WHEN p.Monthly_Charges < 100 THEN '$70 - $99'
        ELSE '$100 and above'
    END

ORDER BY MIN(p.Monthly_Charges);

-- Churn Rate by Internet Service
-- Does the type of internet service relate to customer churn? 5
SELECT
    s.Internet_Service,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,

    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate

FROM Service s
JOIN ChurnOutcome co
    ON s.CustomerID = co.CustomerID

GROUP BY s.Internet_Service
ORDER BY Churn_Rate DESC;

-- Churn Rate by Tech Support
-- Are customers without technical support more likely to leave? 6
SELECT
    v.Tech_Support,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM ValueAdded v
JOIN ChurnOutcome co
    ON v.CustomerID = co.CustomerID
GROUP BY v.Tech_Support
ORDER BY Churn_Rate DESC;


-- Churn Rate by Gender
-- Is there a difference in churn between male and female customers? 7
SELECT
    c.Gender,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM Customer c
JOIN ChurnOutcome co
    ON c.CustomerID = co.CustomerID
GROUP BY c.Gender
ORDER BY Churn_Rate DESC;


-- Churn Rate by Senior Citizen
-- Are senior citizens more likely to churn? 8
SELECT
    CASE
        WHEN c.Senior_Citizen = 1 THEN 'Senior Citizen'
        ELSE 'Non-Senior Citizen'
    END AS Customer_Type,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM Customer c
JOIN ChurnOutcome co
    ON c.CustomerID = co.CustomerID
GROUP BY c.Senior_Citizen
ORDER BY Churn_Rate DESC;


-- Churn Rate by Online Security
-- Does having online security relate to customer churn? 9
SELECT
    v.Online_Security,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM ValueAdded v
JOIN ChurnOutcome co
    ON v.CustomerID = co.CustomerID
GROUP BY v.Online_Security
ORDER BY Churn_Rate DESC;


-- Churn Rate by Partner Status
-- Does having a partner relate to customer churn? 10
SELECT
    CASE
        WHEN c.Partner = 1 THEN 'With Partner'
        ELSE 'Without Partner'
    END AS Partner_Status,
    COUNT(*) AS Total_Customers,
    SUM(co.Churn_Value) AS Churned_Customers,
    CAST(
        SUM(co.Churn_Value) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Churn_Rate
FROM Customer c
JOIN ChurnOutcome co
    ON c.CustomerID = co.CustomerID
GROUP BY c.Partner
ORDER BY Churn_Rate DESC;


-- Average Charges by Churn Status
-- Do churned customers pay more or less than retained customers? 11
SELECT
    co.Churn_Label,
    COUNT(*) AS Total_Customers,
    CAST(
        AVG(p.Monthly_Charges)
        AS DECIMAL(10,2)
    ) AS Avg_Monthly_Charges,
    CAST(
        AVG(p.Total_Charges)
        AS DECIMAL(10,2)
    ) AS Avg_Total_Charges
FROM Payment p
JOIN ChurnOutcome co
    ON p.CustomerID = co.CustomerID
GROUP BY co.Churn_Label;


-- Average Tenure by Churn Status
-- Do churned customers generally stay for a shorter period? 12
SELECT
    co.Churn_Label,
    COUNT(*) AS Total_Customers,
    CAST(
        AVG(s.Tenure_Months * 1.0)
        AS DECIMAL(10,2)
    ) AS Avg_Tenure_Months
FROM Service s
JOIN ChurnOutcome co
    ON s.CustomerID = co.CustomerID
GROUP BY co.Churn_Label;


-- Customers with Zero Tenure
-- How many customers have a tenure of zero months? 13
SELECT
    COUNT(*) AS Customers_With_Zero_Tenure
FROM Service
WHERE Tenure_Months = 0;


-- Missing Total Charges
-- How many customers have a missing Total_Charges value? 14
SELECT
    COUNT(*) AS Customers_Missing_Total_Charges
FROM Payment
WHERE Total_Charges IS NULL;


-- Missing Total Charges and Zero Tenure
-- Are customers with missing Total_Charges exactly the zero-tenure customers? 15
SELECT
    COUNT(*) AS Missing_Total_Charges_And_Zero_Tenure
FROM Payment p
JOIN Service s
    ON p.CustomerID = s.CustomerID
WHERE p.Total_Charges IS NULL
AND s.Tenure_Months = 0;
