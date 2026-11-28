CREATE DATABASE AdPulse_BI
USE AdPulse_BI
-------------------------------------
-- 1. Channels
CREATE TABLE Channels (
    Channel_ID     INT PRIMARY KEY,
    Channel_Name   VARCHAR(100)  NOT NULL,
    Channel_Type   VARCHAR(100)  NOT NULL,
    Platform       VARCHAR(50)   ,
    Channel_Group  VARCHAR(100)   ,
    Imported_By    VARCHAR(100)  ,
    Temp_Column INT  ,
)
-- 2. Campaigns
CREATE TABLE Campaigns (
    Campaign_ID INT PRIMARY KEY,
    Campaign_Name VARCHAR(150) NOT NULL,
    Channel_ID INT NOT NULL,
    Objective VARCHAR(100),
    Target_Country VARCHAR(100),
    Target_Audience VARCHAR(100),
    Start_Date  DATE,
    End_Date DATE,
    Planned_Budget DECIMAL(18,2),
    Campaign_Status VARCHAR(50),
    Internal_Comment VARCHAR(255),
    Legacy_Code VARCHAR(50),

    FOREIGN KEY (Channel_ID)
    REFERENCES Channels(Channel_ID)
)

-- 3. Ad_Groups
CREATE TABLE Ad_Groups (
    AdGroup_ID INT PRIMARY KEY,
    Campaign_ID INT NOT NULL,
    AdGroup_Name VARCHAR(100) NOT NULL,
    Audience_Type VARCHAR(100),
    Device_Targeting VARCHAR(100),

    FOREIGN KEY (Campaign_ID)
    REFERENCES Campaigns(Campaign_ID)
)

-- 4. Daily_Performance
CREATE TABLE Daily_Performance (
    Performance_ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    [Date] DATE,
    Campaign_ID INT NOT NULL,
    AdGroup_ID INT NOT NULL,
    Channel_ID INT NOT NULL,
    Spend DECIMAL(18,2),
    Impressions INT,
    Clicks INT,
    Conversions INT,
    Conversion_Value DECIMAL(18,2),
    Upload_Batch INT,
    Unused_Flag VARCHAR(50),
	CTR DECIMAL(12,9),
	Month VARCHAR(7),

    FOREIGN KEY (Campaign_ID)
    REFERENCES Campaigns(Campaign_ID),

    FOREIGN KEY (AdGroup_ID)
    REFERENCES Ad_Groups(AdGroup_ID),

    FOREIGN KEY (Channel_ID)
    REFERENCES Channels(Channel_ID)
)
-- 5. Conversions
CREATE TABLE Conversions (
    Conversion_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Conversion_Date DATE,
    Revenue DECIMAL(18,2),
    First_Touch_Channel_ID INT NOT NULL,
    Last_Touch_Channel_ID INT NOT NULL,
    Touch_Count INT NOT NULL,
    Order_ID VARCHAR(50) NOT NULL,
    Country VARCHAR(50),
    Conversion_Device VARCHAR(50),
    Export_Note VARCHAR(100),

    FOREIGN KEY (First_Touch_Channel_ID)
    REFERENCES Channels(Channel_ID),

    FOREIGN KEY (Last_Touch_Channel_ID)
    REFERENCES Channels(Channel_ID)
);
-- 6. Touchpoints
CREATE TABLE Touchpoints (
    Touchpoint_ID INT PRIMARY KEY,
    Conversion_ID INT NOT NULL,
    Customer_ID INT NOT NULL,
    Touch_Date DATE,
    Channel_ID INT NOT NULL,
    Touch_Sequence INT NOT NULL,
    Touchpoint_Type VARCHAR(50),
    Raw_Source_File VARCHAR(100),

    FOREIGN KEY (Conversion_ID)
    REFERENCES Conversions(Conversion_ID),

    FOREIGN KEY (Channel_ID)
    REFERENCES Channels(Channel_ID)
)
------------

ALTER TABLE Daily_Performance
ALTER COLUMN [Month] VARCHAR(50) ;
-------------------------------------------
EXEC sp_MSforeachtable
'SELECT ''?'' AS Table_Name,
       COUNT(*) AS Total_Rows
FROM ?';
-------------------------------Missing Value-------------------------------
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_ID,
    SUM(CASE WHEN Channel_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_Name,
    SUM(CASE WHEN Channel_Type IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_Type,
    SUM(CASE WHEN Platform IS NULL THEN 1 ELSE 0 END) AS Missing_Platform,
    SUM(CASE WHEN Channel_Group IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_Group,
    SUM(CASE WHEN Imported_By IS NULL THEN 1 ELSE 0 END) AS Missing_Imported_By,
    SUM(CASE WHEN Temp_Column IS NULL THEN 1 ELSE 0 END) AS Missing_Temp_Column
FROM Channels;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Campaign_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Campaign_ID,
    SUM(CASE WHEN Campaign_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Campaign_Name,
    SUM(CASE WHEN Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_ID,
    SUM(CASE WHEN Objective IS NULL THEN 1 ELSE 0 END) AS Missing_Objective,
    SUM(CASE WHEN Target_Country IS NULL THEN 1 ELSE 0 END) AS Missing_Target_Country,
    SUM(CASE WHEN Target_Audience IS NULL THEN 1 ELSE 0 END) AS Missing_Target_Audience,
    SUM(CASE WHEN Start_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Start_Date,
    SUM(CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END) AS Missing_End_Date,
    SUM(CASE WHEN Planned_Budget IS NULL THEN 1 ELSE 0 END) AS Missing_Planned_Budget,
    SUM(CASE WHEN Campaign_Status IS NULL THEN 1 ELSE 0 END) AS Missing_Campaign_Status,
    SUM(CASE WHEN Internal_Comment IS NULL THEN 1 ELSE 0 END) AS Missing_Internal_Comment,
    SUM(CASE WHEN Legacy_Code IS NULL THEN 1 ELSE 0 END) AS Missing_Legacy_Code
FROM Campaigns;
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN AdGroup_ID IS NULL THEN 1 ELSE 0 END) AS Missing_AdGroup_ID,
    SUM(CASE WHEN Campaign_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Campaign_ID,
    SUM(CASE WHEN AdGroup_Name IS NULL THEN 1 ELSE 0 END) AS Missing_AdGroup_Name,
    SUM(CASE WHEN Audience_Type IS NULL THEN 1 ELSE 0 END) AS Missing_Audience_Type,
    SUM(CASE WHEN Device_Targeting IS NULL THEN 1 ELSE 0 END) AS Missing_Device_Targeting
FROM Ad_Groups;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Performance_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Performance_ID,
    SUM(CASE WHEN [Date] IS NULL THEN 1 ELSE 0 END) AS Missing_Date,
    SUM(CASE WHEN Campaign_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Campaign_ID,
    SUM(CASE WHEN AdGroup_ID IS NULL THEN 1 ELSE 0 END) AS Missing_AdGroup_ID,
    SUM(CASE WHEN Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_ID,
    SUM(CASE WHEN Spend IS NULL THEN 1 ELSE 0 END) AS Missing_Spend,
    SUM(CASE WHEN Impressions IS NULL THEN 1 ELSE 0 END) AS Missing_Impressions,
    SUM(CASE WHEN Clicks IS NULL THEN 1 ELSE 0 END) AS Missing_Clicks,
    SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS Missing_Conversions,
    SUM(CASE WHEN Conversion_Value IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_Value,
    SUM(CASE WHEN Upload_Batch IS NULL THEN 1 ELSE 0 END) AS Missing_Upload_Batch,
    SUM(CASE WHEN Unused_Flag IS NULL THEN 1 ELSE 0 END) AS Missing_Unused_Flag,
    SUM(CASE WHEN CTR IS NULL THEN 1 ELSE 0 END) AS Missing_CTR,
    SUM(CASE WHEN [Month] IS NULL THEN 1 ELSE 0 END) AS Missing_Month
FROM Daily_Performance;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Conversion_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_ID,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Customer_ID,
    SUM(CASE WHEN Conversion_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_Date,
    SUM(CASE WHEN Revenue IS NULL THEN 1 ELSE 0 END) AS Missing_Revenue,
    SUM(CASE WHEN First_Touch_Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_First_Touch_Channel,
    SUM(CASE WHEN Last_Touch_Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Last_Touch_Channel,
    SUM(CASE WHEN Touch_Count IS NULL THEN 1 ELSE 0 END) AS Missing_Touch_Count,
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Order_ID,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN Conversion_Device IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_Device,
    SUM(CASE WHEN Export_Note IS NULL THEN 1 ELSE 0 END) AS Missing_Export_Note
FROM Conversions;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Touchpoint_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Touchpoint_ID,
    SUM(CASE WHEN Conversion_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_ID,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Customer_ID,
    SUM(CASE WHEN Touch_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Touch_Date,
    SUM(CASE WHEN Channel_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Channel_ID,
    SUM(CASE WHEN Touch_Sequence IS NULL THEN 1 ELSE 0 END) AS Missing_Touch_Sequence,
    SUM(CASE WHEN Touchpoint_Type IS NULL THEN 1 ELSE 0 END) AS Missing_Touchpoint_Type,
    SUM(CASE WHEN Raw_Source_File IS NULL THEN 1 ELSE 0 END) AS Missing_Raw_Source_File
FROM Touchpoints;
-----------------------------------------------Duplicate Records---------------
SELECT
    Channel_ID,
    COUNT(*) AS Duplicate_Count
FROM Channels
GROUP BY Channel_ID
HAVING COUNT(*) > 1;

SELECT
    Campaign_ID,
    COUNT(*) AS Duplicate_Count
FROM Campaigns
GROUP BY Campaign_ID
HAVING COUNT(*) > 1;

SELECT
    AdGroup_ID,
    COUNT(*) AS Duplicate_Count
FROM Ad_Groups
GROUP BY AdGroup_ID
HAVING COUNT(*) > 1;
SELECT
    Performance_ID,
    COUNT(*) AS Duplicate_Count
FROM Daily_Performance
GROUP BY Performance_ID
HAVING COUNT(*) > 1;

SELECT
    Conversion_ID,
    COUNT(*) AS Duplicate_Count
FROM Conversions
GROUP BY Conversion_ID
HAVING COUNT(*) > 1;

SELECT
    Touchpoint_ID,
    COUNT(*) AS Duplicate_Count
FROM Touchpoints
GROUP BY Touchpoint_ID
HAVING COUNT(*) > 1;
------------------------------------------------------------
SELECT
    SUM(CASE WHEN Spend < 0 THEN 1 ELSE 0 END) AS Negative_Spend,
    SUM(CASE WHEN Impressions < 0 THEN 1 ELSE 0 END) AS Negative_Impressions,
    SUM(CASE WHEN Clicks < 0 THEN 1 ELSE 0 END) AS Negative_Clicks,
    SUM(CASE WHEN Conversions < 0 THEN 1 ELSE 0 END) AS Negative_Conversions,
    SUM(CASE WHEN Conversion_Value < 0 THEN 1 ELSE 0 END) AS Negative_Conversion_Value

FROM Daily_Performance;

SELECT *
FROM Daily_Performance
WHERE Spend < 0;

UPDATE Daily_Performance
SET Spend = ABS(Spend)
WHERE Spend < 0;

SELECT COUNT(*) AS Negative_Spend
FROM Daily_Performance
WHERE Spend < 0;
SELECT
    COUNT(*) AS Negative_Budget_Count
FROM Campaigns
WHERE Planned_Budget < 0;
SELECT
    COUNT(*) AS Negative_Revenue_Count
FROM Conversions
WHERE Revenue < 0;
SELECT
    COUNT(*) AS Negative_Conversion_Value
FROM Daily_Performance
WHERE Conversion_Value < 0;
------------------------------------------------------------------
SELECT *
FROM Campaigns
WHERE End_Date < Start_Date;


SELECT Campaign_ID, Campaign_Status, Start_Date, End_Date
FROM Campaigns WHERE End_Date = '1900-01-01';
SELECT Campaign_ID, Campaign_Status, Start_Date, End_Date
FROM Campaigns WHERE Start_Date = '1900-01-01';


UPDATE Campaigns
SET End_Date = NULL
WHERE End_Date = '1900-01-01';

UPDATE Campaigns
SET Start_Date = NULL
WHERE Start_Date = '1900-01-01';




--------------------------Basic SQL Queries-----------------------
SELECT *
FROM Campaigns;

SELECT *
FROM Campaigns
WHERE Planned_Budget > 0;

SELECT *
FROM Campaigns
ORDER BY Planned_Budget DESC;

SELECT DISTINCT Campaign_Status
FROM Campaigns;


SELECT COUNT(*) AS Total_Campaigns
FROM Campaigns;
SELECT
    SUM(Planned_Budget) AS Total_Planned_Budget
FROM Campaigns;

SELECT
    AVG(Planned_Budget) AS Average_Budget
FROM Campaigns;

SELECT
    MIN(Planned_Budget) AS Minimum_Budget
FROM Campaigns;

SELECT
    MAX(Planned_Budget) AS Maximum_Budget
FROM Campaigns;
