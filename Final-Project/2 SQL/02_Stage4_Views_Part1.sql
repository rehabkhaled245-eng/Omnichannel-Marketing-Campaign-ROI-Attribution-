-- المرحلة الرابعة الجزء الاول اول اربعة فيوز
USE AdPulse_BI;
GO

-- المرحلة الرابعة بند 1 اداء الحملات
CREATE OR ALTER VIEW vw_Campaign_Performance AS
SELECT 
    c.Campaign_ID, 
    c.Campaign_Name, 
    ch.Channel_ID, 
    ch.Channel_Name, 
    ch.Platform,
    c.Objective, 
    c.Target_Country, 
    c.Target_Audience, 
    c.Start_Date, 
    c.End_Date,
    c.Planned_Budget, 
    c.Campaign_Status,
    SUM(dp.Spend) AS Actual_Spend,
    (c.Planned_Budget - SUM(dp.Spend)) AS Budget_Variance,
    SUM(CAST(dp.Impressions AS BIGINT)) AS Total_Impressions,
    SUM(CAST(dp.Clicks AS BIGINT)) AS Total_Clicks,
    SUM(dp.Conversions) AS Total_Conversions,
    SUM(dp.Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(dp.Clicks) * 100.0 / NULLIF(SUM(CAST(dp.Impressions AS BIGINT)), 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Conversions), 0) AS DECIMAL(10, 2)) AS CPA,
    CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue,
    CAST((SUM(dp.Conversion_Value) - SUM(dp.Spend)) * 100.0 / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROI_DailyValue_Pct,
    CAST(SUM(dp.Conversions) * 100.0 / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM Campaigns c
LEFT JOIN Channels ch ON c.Channel_ID = ch.Channel_ID
LEFT JOIN Daily_Performance dp ON c.Campaign_ID = dp.Campaign_ID
GROUP BY 
    c.Campaign_ID, c.Campaign_Name, ch.Channel_ID, ch.Channel_Name, ch.Platform, 
    c.Objective, c.Target_Country, c.Target_Audience, c.Start_Date, c.End_Date, 
    c.Planned_Budget, c.Campaign_Status;
GO

-- المرحلة الرابعة بند 2 اداء القنوات
CREATE OR ALTER VIEW vw_Channel_Performance AS
WITH DailyStats AS (
    SELECT 
        Channel_ID, 
        SUM(Spend) AS Total_Spend, 
        SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
        SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks, 
        SUM(Conversions) AS Daily_Conversions,
        SUM(Conversion_Value) AS Daily_Conversion_Value
    FROM Daily_Performance 
    GROUP BY Channel_ID
),
LastTouchStats AS (
    SELECT 
        Last_Touch_Channel_ID AS Channel_ID, 
        COUNT(Conversion_ID) AS Conversions_LastTouch, 
        SUM(Revenue) AS Revenue_LastTouch
    FROM Conversions 
    GROUP BY Last_Touch_Channel_ID
),
FirstTouchStats AS (
    SELECT 
        First_Touch_Channel_ID AS Channel_ID, 
        COUNT(Conversion_ID) AS Conversions_FirstTouch, 
        SUM(Revenue) AS Revenue_FirstTouch
    FROM Conversions 
    GROUP BY First_Touch_Channel_ID
)
SELECT 
    ch.Channel_ID, 
    ch.Channel_Name, 
    ch.Channel_Type, 
    ch.Platform, 
    ch.Channel_Group,
    ds.Total_Spend, 
    ds.Total_Impressions, 
    ds.Total_Clicks, 
    ds.Daily_Conversions, 
    ds.Daily_Conversion_Value,
    lt.Conversions_LastTouch, 
    lt.Revenue_LastTouch, 
    ft.Conversions_FirstTouch, 
    ft.Revenue_FirstTouch,
    CAST(ds.Total_Clicks * 100.0 / NULLIF(ds.Total_Impressions, 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(ds.Total_Spend / NULLIF(ds.Total_Clicks, 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(ds.Total_Spend / NULLIF(ds.Daily_Conversions, 0) AS DECIMAL(10, 2)) AS CPA_Daily,
    CAST(ds.Total_Spend / NULLIF(lt.Conversions_LastTouch, 0) AS DECIMAL(10, 2)) AS CPA_LastTouch,
    CAST(lt.Revenue_LastTouch / NULLIF(ds.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROAS_LastTouch,
    CAST((lt.Revenue_LastTouch - ds.Total_Spend) * 100.0 / NULLIF(ds.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROI_LastTouch_Pct,
    CAST(ds.Daily_Conversions * 100.0 / NULLIF(ds.Total_Clicks, 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM Channels ch
LEFT JOIN DailyStats ds ON ch.Channel_ID = ds.Channel_ID
LEFT JOIN LastTouchStats lt ON ch.Channel_ID = lt.Channel_ID
LEFT JOIN FirstTouchStats ft ON ch.Channel_ID = ft.Channel_ID;
GO

-- المرحلة الرابعة بند 3 اداء مجموعات الاعلانات
CREATE OR ALTER VIEW vw_AdGroup_Performance AS
SELECT 
    ag.AdGroup_ID, 
    ag.AdGroup_Name, 
    ag.Audience_Type, 
    ag.Device_Targeting,
    c.Campaign_ID, 
    c.Campaign_Name, 
    ch.Channel_Name, 
    ch.Platform,
    SUM(dp.Spend) AS Total_Spend, 
    SUM(CAST(dp.Impressions AS BIGINT)) AS Total_Impressions,
    SUM(CAST(dp.Clicks AS BIGINT)) AS Total_Clicks, 
    SUM(dp.Conversions) AS Total_Conversions,
    SUM(dp.Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(dp.Clicks) * 100.0 / NULLIF(SUM(CAST(dp.Impressions AS BIGINT)), 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Conversions), 0) AS DECIMAL(10, 2)) AS CPA,
    CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue,
    CAST(SUM(dp.Conversions) * 100.0 / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM Ad_Groups ag
LEFT JOIN Campaigns c ON ag.Campaign_ID = c.Campaign_ID
LEFT JOIN Channels ch ON c.Channel_ID = ch.Channel_ID
LEFT JOIN Daily_Performance dp ON ag.AdGroup_ID = dp.AdGroup_ID
GROUP BY 
    ag.AdGroup_ID, ag.AdGroup_Name, ag.Audience_Type, ag.Device_Targeting,
    c.Campaign_ID, c.Campaign_Name, ch.Channel_Name, ch.Platform;
GO

-- المرحلة الرابعة بند 4 الاداء اليومي
CREATE OR ALTER VIEW vw_Daily_Performance AS
SELECT 
    dp.[Date], 
    DATENAME(WEEKDAY, dp.[Date]) AS Day_Of_Week, 
    DATEPART(WEEK, dp.[Date]) AS Week_Number,
    FORMAT(dp.[Date], 'yyyy-MM') AS Year_Month, 
    ch.Channel_ID, 
    ch.Channel_Name, 
    ch.Platform,
    c.Campaign_ID, 
    c.Campaign_Name,
    SUM(dp.Spend) AS Total_Spend, 
    SUM(CAST(dp.Impressions AS BIGINT)) AS Total_Impressions,
    SUM(CAST(dp.Clicks AS BIGINT)) AS Total_Clicks, 
    SUM(dp.Conversions) AS Total_Conversions,
    SUM(dp.Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(dp.Clicks) * 100.0 / NULLIF(SUM(CAST(dp.Impressions AS BIGINT)), 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(SUM(dp.Spend) / NULLIF(SUM(dp.Conversions), 0) AS DECIMAL(10, 2)) AS CPA,
    CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue,
    CAST(SUM(dp.Conversions) * 100.0 / NULLIF(SUM(dp.Clicks), 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM Daily_Performance dp
LEFT JOIN Channels ch ON dp.Channel_ID = ch.Channel_ID
LEFT JOIN Campaigns c ON dp.Campaign_ID = c.Campaign_ID
WHERE dp.[Date] IS NOT NULL
GROUP BY 
    dp.[Date], DATENAME(WEEKDAY, dp.[Date]), DATEPART(WEEK, dp.[Date]), FORMAT(dp.[Date], 'yyyy-MM'),
    ch.Channel_ID, ch.Channel_Name, ch.Platform, c.Campaign_ID, c.Campaign_Name;
GO