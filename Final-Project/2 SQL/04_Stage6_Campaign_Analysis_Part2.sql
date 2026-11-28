USE AdPulse_BI;
GO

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

-- بند 4 تحديد افضل 10 حملات من حيث العائد ROAS
SELECT TOP 10
    Campaign_Name,
    Channel_Name,
    Objective,
    Actual_Spend,
    Total_Conversions,
    Total_Conversion_Value,
    ROAS_DailyValue,
    ROI_DailyValue_Pct
FROM vw_Campaign_Performance
WHERE Actual_Spend > 0
ORDER BY ROAS_DailyValue DESC;
GO

-- بند 5 تحديد اضعف 10 حملات من حيث العائد ROAS وتحتاج مراجعة
SELECT TOP 10
    Campaign_Name,
    Channel_Name,
    Objective,
    Campaign_Status,
    Actual_Spend,
    Total_Conversions,
    Total_Conversion_Value,
    CPA,
    ROAS_DailyValue,
    ROI_DailyValue_Pct
FROM vw_Campaign_Performance
WHERE Actual_Spend > 0
ORDER BY ROAS_DailyValue ASC;
GO

-- بند 6 مقارنة اداء الحملات حسب الهدف Objective وحالة الحملة Campaign_Status
SELECT 
    Objective,
    Campaign_Status,
    COUNT(Campaign_ID) AS Campaigns_Count,
    SUM(Planned_Budget) AS Total_Planned_Budget,
    SUM(Actual_Spend) AS Total_Actual_Spend,
    SUM(Budget_Variance) AS Total_Budget_Variance,
    SUM(Total_Conversions) AS Total_Conversions,
    SUM(Total_Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(Total_Conversion_Value) / NULLIF(SUM(Actual_Spend), 0) AS DECIMAL(10, 2)) AS Overall_ROAS
FROM vw_Campaign_Performance
GROUP BY Objective, Campaign_Status
ORDER BY Total_Actual_Spend DESC;
GO