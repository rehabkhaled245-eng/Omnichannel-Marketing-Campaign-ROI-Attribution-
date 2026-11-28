-- المرحلة الرابعة الجزء الثاني باقي الاربعة فيوز
USE AdPulse_BI;
GO

-- المرحلة الرابعة بند 5 الاداء الشهري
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

-- المرحلة الرابعة بند 6 تحليل التحويلات
CREATE OR ALTER VIEW vw_Conversion_Analysis AS
SELECT 
    conv.Conversion_ID, 
    conv.Order_ID, 
    conv.Customer_ID, 
    conv.Conversion_Date,
    FORMAT(conv.Conversion_Date, 'yyyy-MM') AS Conversion_Month, 
    conv.Revenue, 
    conv.Touch_Count,
    CASE 
        WHEN conv.Touch_Count = 1 THEN 'Single-Touch (1)' 
        WHEN conv.Touch_Count BETWEEN 2 AND 3 THEN 'Short Journey (2-3)' 
        ELSE 'Multi-Touch (4+)' 
    END AS Journey_Length_Category,
    conv.Country, 
    conv.Conversion_Device,
    ft_ch.Channel_Name AS First_Touch_Channel, 
    ft_ch.Platform AS First_Touch_Platform,
    lt_ch.Channel_Name AS Last_Touch_Channel, 
    lt_ch.Platform AS Last_Touch_Platform,
    CASE 
        WHEN conv.First_Touch_Channel_ID = conv.Last_Touch_Channel_ID THEN 'Same Channel' 
        ELSE 'Cross-Channel' 
    END AS Attribution_Path_Type
FROM Conversions conv
LEFT JOIN Channels ft_ch ON conv.First_Touch_Channel_ID = ft_ch.Channel_ID
LEFT JOIN Channels lt_ch ON conv.Last_Touch_Channel_ID = lt_ch.Channel_ID;
GO

-- المرحلة الرابعة بند 7 رحلة العميل ونقاط التفاعل
CREATE OR ALTER VIEW vw_Customer_Journey AS
SELECT 
    tp.Touchpoint_ID, 
    tp.Conversion_ID, 
    tp.Customer_ID, 
    tp.Touch_Date, 
    tp.Touch_Sequence, 
    tp.Touchpoint_Type,
    ch.Channel_ID, 
    ch.Channel_Name, 
    ch.Platform,
    conv.Conversion_Date, 
    conv.Revenue AS Conversion_Revenue, 
    conv.Touch_Count AS Total_Touches,
    DATEDIFF(DAY, tp.Touch_Date, conv.Conversion_Date) AS Days_Before_Conversion,
    CASE 
        WHEN tp.Touch_Sequence = 1 THEN 'First Touch' 
        WHEN tp.Touch_Sequence = conv.Touch_Count THEN 'Last Touch' 
        ELSE 'Assist / Middle Touch' 
    END AS Touch_Role
FROM Touchpoints tp
LEFT JOIN Channels ch ON tp.Channel_ID = ch.Channel_ID
LEFT JOIN Conversions conv ON tp.Conversion_ID = conv.Conversion_ID;
GO

-- المرحلة الرابعة بند 8 مقارنة الاسناد الاول والاخير
CREATE OR ALTER VIEW vw_Attribution_Analysis AS
WITH FirstTouch AS (
    SELECT First_Touch_Channel_ID AS Channel_ID, COUNT(Conversion_ID) AS FT_Conversions, SUM(Revenue) AS FT_Revenue
    FROM Conversions GROUP BY First_Touch_Channel_ID
),
LastTouch AS (
    SELECT Last_Touch_Channel_ID AS Channel_ID, COUNT(Conversion_ID) AS LT_Conversions, SUM(Revenue) AS LT_Revenue
    FROM Conversions GROUP BY Last_Touch_Channel_ID
),
AssistTouches AS (
    SELECT tp.Channel_ID, COUNT(DISTINCT tp.Conversion_ID) AS Assisted_Conversions
    FROM Touchpoints tp JOIN Conversions c ON tp.Conversion_ID = c.Conversion_ID
    WHERE tp.Touch_Sequence > 1 AND tp.Touch_Sequence < c.Touch_Count GROUP BY tp.Channel_ID
)
SELECT 
    ch.Channel_ID, 
    ch.Channel_Name, 
    ch.Platform,
    ISNULL(ft.FT_Conversions, 0) AS First_Touch_Conversions, 
    ISNULL(ft.FT_Revenue, 0) AS First_Touch_Revenue,
    ISNULL(lt.LT_Conversions, 0) AS Last_Touch_Conversions, 
    ISNULL(lt.LT_Revenue, 0) AS Last_Touch_Revenue,
    ISNULL(ast.Assisted_Conversions, 0) AS Middle_Assisted_Conversions,
    (ISNULL(lt.LT_Conversions, 0) - ISNULL(ft.FT_Conversions, 0)) AS Conversion_Diff_LT_vs_FT,
    (ISNULL(lt.LT_Revenue, 0) - ISNULL(ft.FT_Revenue, 0)) AS Revenue_Diff_LT_vs_FT,
    CASE 
        WHEN ISNULL(ft.FT_Conversions, 0) > ISNULL(lt.LT_Conversions, 0) THEN 'Discovery / Introducer Channel'
        WHEN ISNULL(lt.LT_Conversions, 0) > ISNULL(ft.FT_Conversions, 0) THEN 'Closer / Converter Channel'
        ELSE 'Balanced Channel' 
    END AS Channel_Funnel_Role
FROM Channels ch
LEFT JOIN FirstTouch ft ON ch.Channel_ID = ft.Channel_ID
LEFT JOIN LastTouch lt ON ch.Channel_ID = lt.Channel_ID
LEFT JOIN AssistTouches ast ON ch.Channel_ID = ast.Channel_ID;
GO
