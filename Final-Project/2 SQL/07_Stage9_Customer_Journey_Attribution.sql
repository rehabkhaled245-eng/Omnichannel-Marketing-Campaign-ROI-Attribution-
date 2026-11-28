USE AdPulse_BI;
GO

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

-- بند 1 مقارنة First-Touch مقابل Last-Touch وعدد التحويلات المساعدة لكل قناة
SELECT * 
FROM vw_Attribution_Analysis
ORDER BY Last_Touch_Revenue DESC;
GO

-- بند 2 تحليل عدد نقاط التفاعل Touchpoints قبل التحويل وتأثيرها على الايرادات
SELECT 
    Touch_Count,
    COUNT(Conversion_ID) AS Total_Conversions,
    SUM(Revenue) AS Total_Revenue,
    CAST(AVG(Revenue) AS DECIMAL(10, 2)) AS Avg_Order_Value,
    CAST(COUNT(Conversion_ID) * 100.0 / (SELECT COUNT(*) FROM Conversions) AS DECIMAL(10, 2)) AS Pct_Of_Conversions
FROM Conversions
GROUP BY Touch_Count
ORDER BY Touch_Count;
GO

-- بند 3 اكتشاف القنوات الاكثر ظهورا في رحلات العملاء بالكامل
SELECT 
    Channel_Name,
    Platform,
    COUNT(Touchpoint_ID) AS Total_Appearances_In_Journeys,
    COUNT(DISTINCT Conversion_ID) AS Unique_Conversions_Touched,
    SUM(CASE WHEN Touch_Role = 'First Touch' THEN 1 ELSE 0 END) AS As_First_Touch,
    SUM(CASE WHEN Touch_Role = 'Assist / Middle Touch' THEN 1 ELSE 0 END) AS As_Middle_Assist,
    SUM(CASE WHEN Touch_Role = 'Last Touch' THEN 1 ELSE 0 END) AS As_Last_Touch
FROM vw_Customer_Journey
GROUP BY Channel_Name, Platform
ORDER BY Total_Appearances_In_Journeys DESC;
GO

-- بند 4 اكثر 10 مسارات قنوات مشتركة في رحلات العملاء
WITH JourneyPaths AS (
    SELECT 
        Conversion_ID,
        STRING_AGG(CAST(Channel_Name AS VARCHAR(MAX)), ' -> ') WITHIN GROUP (ORDER BY Touch_Sequence) AS Customer_Path
    FROM vw_Customer_Journey
    GROUP BY Conversion_ID
)
SELECT TOP 10
    jp.Customer_Path,
    COUNT(c.Conversion_ID) AS Total_Conversions,
    SUM(c.Revenue) AS Total_Revenue,
    CAST(AVG(c.Revenue) AS DECIMAL(10, 2)) AS Avg_Order_Value
FROM JourneyPaths jp
JOIN Conversions c ON jp.Conversion_ID = c.Conversion_ID
GROUP BY jp.Customer_Path
ORDER BY Total_Conversions DESC;
GO
