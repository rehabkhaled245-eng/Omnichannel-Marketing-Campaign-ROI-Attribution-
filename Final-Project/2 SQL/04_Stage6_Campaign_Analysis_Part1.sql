-- المرحلة السادسة الجزء الاول انشاء فيو الحملات وتحليل المؤشرات والميزانية
USE AdPulse_BI;
GO

-- التأكد من انشاء فيو اداء الحملات اولا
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

-- بند 1 عرض جميع المؤشرات ومقارنة الميزانية المخططة بالانفاق الفعلي لكل حملة
SELECT 
    Campaign_ID,
    Campaign_Name,
    Channel_Name,
    Objective,
    Campaign_Status,
    Planned_Budget,
    Actual_Spend,
    Budget_Variance,
    Total_Impressions,
    Total_Clicks,
    Total_Conversions,
    Total_Conversion_Value,
    CTR_Pct,
    CPC,
    CPA,
    ROAS_DailyValue,
    ROI_DailyValue_Pct
FROM vw_Campaign_Performance
ORDER BY Actual_Spend DESC;
GO

-- بند 2 تحديد اعلى 10 حملات انفاقا
SELECT TOP 10
    Campaign_Name,
    Channel_Name,
    Planned_Budget,
    Actual_Spend,
    Total_Conversions,
    ROAS_DailyValue
FROM vw_Campaign_Performance
ORDER BY Actual_Spend DESC;
GO

-- بند 3 تحديد اعلى 10 حملات تحقيقا للتحويلات
SELECT TOP 10
    Campaign_Name,
    Channel_Name,
    Total_Conversions,
    Actual_Spend,
    CPA,
    ROAS_DailyValue
FROM vw_Campaign_Performance
ORDER BY Total_Conversions DESC;
GO
