USE AdPulse_BI;
GO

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

-- بند 1 مقارنة شاملة للقنوات وترتيبها حسب الانفاق والايرادات والعائد
SELECT 
    Channel_Name,
    Platform,
    Channel_Type,
    Total_Spend,
    Total_Impressions,
    Total_Clicks,
    Daily_Conversions,
    Conversions_LastTouch,
    Revenue_LastTouch,
    Conversions_FirstTouch,
    Revenue_FirstTouch,
    CTR_Pct,
    CPC,
    CPA_LastTouch,
    ROAS_LastTouch,
    ROI_LastTouch_Pct,
    RANK() OVER (ORDER BY Total_Spend DESC) AS Spend_Rank,
    RANK() OVER (ORDER BY Revenue_LastTouch DESC) AS Revenue_Rank,
    RANK() OVER (ORDER BY ROAS_LastTouch DESC) AS ROAS_Rank
FROM vw_Channel_Performance
ORDER BY Total_Spend DESC;
GO

-- بند 2 مقارنة دور القنوات بين جذب العملاء في البداية واغلاق البيع في النهاية
SELECT 
    Channel_Name,
    Platform,
    Conversions_FirstTouch,
    Revenue_FirstTouch,
    Conversions_LastTouch,
    Revenue_LastTouch,
    (Conversions_LastTouch - Conversions_FirstTouch) AS Net_Conversion_Shift,
    (Revenue_LastTouch - Revenue_FirstTouch) AS Net_Revenue_Shift
FROM vw_Channel_Performance
ORDER BY Revenue_LastTouch DESC;
GO
