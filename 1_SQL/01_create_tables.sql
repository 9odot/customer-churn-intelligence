use TelcoChurnDB

create table Location (
     Zip_Code int not null primary key,
     City nvarchar(50) not null,
     State nvarchar(50) not null,
     Latitude decimal(9,6) not null,
     Longitude decimal(9,6) not null
);

create table Customer (
     CustomerID nvarchar(50) not null  primary key,
     Zip_Code int not null references Location(Zip_Code),
     Gender nvarchar(50) not null,
     Senior_Citizen bit not null ,
     Partner bit not null,
     Dependents bit not null
);

create table Service(
     CustomerID nvarchar(50) not null  primary key,
     constraint fk_service foreign key (CustomerID) references Customer(CustomerID),
     Phone_Service bit not null,
     Multiple_Lines nvarchar(50) not null,
     Internet_Service nvarchar(50) not null,
     Contract nvarchar(50) not null,
     Tenure_Months int not null
     );

  create table ValueAdded(
       CustomerID nvarchar(50) not null  primary key,
       constraint fk_valueAdded foreign key (CustomerID) references Customer(CustomerID),
       Online_Security nvarchar(25) not null,
       Online_Backup nvarchar(25) not null,
       Device_Protection nvarchar(25) not null,
       Tech_Support nvarchar(25) not null,
       Streaming_TV nvarchar(25) not null,
       Streaming_Movies nvarchar(25) not null
   );

create table Payment(
     CustomerID nvarchar(50) not null  primary key,
     constraint fk_payment foreign key (CustomerID) references Customer(CustomerID),
     Paperless_Billing bit not null,
     Payment_Method nvarchar(50) not null,
     Monthly_Charges decimal(8,2) not null,
     Total_Charges decimal(10,2) null
  );


 create table ChurnOutcome (
      CustomerID nvarchar(50) not null  primary key,
      constraint fk_churnOutCome foreign key (CustomerID) references Customer(CustomerID),
      Churn_Label nvarchar(50) not null,
      Churn_Value int not null,
      Churn_Score int not null,
      CLTV int not null,
      Churn_Reason nvarchar(100) null
  );





