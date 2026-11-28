USE AdPulse_BI;
GO

CREATE OR ALTER VIEW vw_Monthly_Performance AS
WITH MonthlyPerf AS (
    SELECT 
        FORMAT([Date], 'yyyy-MM') AS Year_Month, 
        YEAR([Date]) AS Perf_Year, 
        MONTH([Date]) AS Perf_Month,
        SUM(Spend) AS Total_Spend, 
        SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
        SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks, 
        SUM(Conversions) AS Daily_Conversions,
        SUM(Conversion_Value) AS Daily_Conversion_Value
    FROM Daily_Performance 
    WHERE [Date] IS NOT NULL 
    GROUP BY FORMAT([Date], 'yyyy-MM'), YEAR([Date]), MONTH([Date])
),
MonthlyRev AS (
    SELECT 
        FORMAT(Conversion_Date, 'yyyy-MM') AS Year_Month, 
        COUNT(Conversion_ID) AS Attributed_Conversions, 
        SUM(Revenue) AS Attributed_Revenue
    FROM Conversions 
    WHERE Conversion_Date IS NOT NULL 
    GROUP BY FORMAT(Conversion_Date, 'yyyy-MM')
)
SELECT 
    COALESCE(mp.Year_Month, mr.Year_Month) AS Year_Month, 
    mp.Perf_Year, 
    mp.Perf_Month,
    mp.Total_Spend, 
    mp.Total_Impressions, 
    mp.Total_Clicks, 
    mp.Daily_Conversions, 
    mp.Daily_Conversion_Value,
    mr.Attributed_Conversions, 
    mr.Attributed_Revenue,
    CAST(mp.Total_Clicks * 100.0 / NULLIF(mp.Total_Impressions, 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(mp.Total_Spend / NULLIF(mp.Total_Clicks, 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(mp.Total_Spend / NULLIF(mp.Daily_Conversions, 0) AS DECIMAL(10, 2)) AS CPA_Daily,
    CAST(mr.Attributed_Revenue / NULLIF(mp.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROAS_Attributed,
    CAST((mr.Attributed_Revenue - mp.Total_Spend) * 100.0 / NULLIF(mp.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROI_Attributed_Pct,
    CAST(mp.Daily_Conversions * 100.0 / NULLIF(mp.Total_Clicks, 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM MonthlyPerf mp 
FULL OUTER JOIN MonthlyRev mr ON mp.Year_Month = mr.Year_Month;
GO

-- بند 1 مقارنة الانفاق والايرادات والتحويلات عبر الشهور ومعدل النمو الشهري
SELECT 
    Year_Month,
    Total_Spend,
    LAG(Total_Spend) OVER (ORDER BY Year_Month) AS Prev_Month_Spend,
    CAST((Total_Spend - LAG(Total_Spend) OVER (ORDER BY Year_Month)) * 100.0 / 
         NULLIF(LAG(Total_Spend) OVER (ORDER BY Year_Month), 0) AS DECIMAL(10, 2)) AS Spend_Growth_Pct,
    Attributed_Conversions,
    Attributed_Revenue,
    CAST((Attributed_Revenue - LAG(Attributed_Revenue) OVER (ORDER BY Year_Month)) * 100.0 / 
         NULLIF(LAG(Attributed_Revenue) OVER (ORDER BY Year_Month), 0) AS DECIMAL(10, 2)) AS Revenue_Growth_Pct,
    ROAS_Attributed,
    ROI_Attributed_Pct
FROM vw_Monthly_Performance
WHERE Year_Month IS NOT NULL
ORDER BY Year_Month;
GO

-- بند 2 تحليل الاداء الاسبوعي والانماط الموسمية حسب ايام الاسبوع
SELECT 
    DATENAME(WEEKDAY, [Date]) AS Day_Of_Week,
    DATEPART(WEEKDAY, [Date]) AS Day_Number,
    SUM(Spend) AS Total_Spend,
    SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
    SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks,
    SUM(Conversions) AS Total_Conversions,
    SUM(Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(Clicks) * 100.0 / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(SUM(Conversion_Value) / NULLIF(SUM(Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue
FROM Daily_Performance
WHERE [Date] IS NOT NULL
GROUP BY DATENAME(WEEKDAY, [Date]), DATEPART(WEEKDAY, [Date])
ORDER BY Day_Number;
GO

-- بند 3 تحديد اعلى 5 ايام تحقيقا للتحويلات
SELECT TOP 5 
    [Date], 
    SUM(Spend) AS Daily_Spend, 
    SUM(Conversions) AS Daily_Conversions, 
    SUM(Conversion_Value) AS Daily_Value
FROM Daily_Performance
WHERE [Date] IS NOT NULL
GROUP BY [Date]
ORDER BY Daily_Conversions DESC;
GO