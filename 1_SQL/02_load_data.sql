use TelcoChurnDB 

go 

insert into Location (Zip_Code,City,State,Latitude,Longitude)
select distinct Zip_Code,City,State,Latitude,Longitude 
from telco_raw

insert into Customer (CustomerID,Zip_Code,Gender,Senior_Citizen,Partner,Dependents)
select CustomerID,Zip_Code,Gender,Senior_Citizen,Partner,Dependents
from telco_raw

insert into Service (CustomerID,Phone_Service,Multiple_Lines,Internet_Service,Contract,Tenure_Months)
select CustomerID,Phone_Service,Multiple_Lines,Internet_Service,Contract,Tenure_Months
from telco_raw

insert into payment (CustomerID,Paperless_Billing,Payment_Method,Monthly_Charges,Total_Charges)
select CustomerID,Paperless_Billing,Payment_Method,Monthly_Charges,try_convert(decimal(10,2), nullif(ltrim(rtrim(Total_Charges)), ''))
from telco_raw

insert into ValueAdded (CustomerID,Online_Security,Online_Backup,Device_Protection,Tech_Support,Streaming_TV,Streaming_Movies)
select CustomerID,Online_Security,Online_Backup,Device_Protection,Tech_Support,Streaming_TV,Streaming_Movies
from telco_raw

insert into ChurnOutcome (CustomerID,Churn_Label,Churn_Value,Churn_Score,CLTV,Churn_Reason)
select CustomerID,Churn_Label,Churn_Value,Churn_Score,CLTV,Churn_Reason
from telco_raw

