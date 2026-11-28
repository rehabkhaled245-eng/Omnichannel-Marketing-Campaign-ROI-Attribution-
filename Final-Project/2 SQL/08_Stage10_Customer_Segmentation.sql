USE AdPulse_BI;
GO

-- بند 1 تقسيم العملاء حسب البلد Country
SELECT 
    Country,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    COUNT(Conversion_ID) AS Total_Conversions,
    SUM(Revenue) AS Total_Revenue,
    CAST(AVG(Revenue) AS DECIMAL(10, 2)) AS Avg_Order_Value,
    CAST(AVG(CAST(Touch_Count AS DECIMAL(10, 2))) AS DECIMAL(10, 2)) AS Avg_Touchpoints
FROM Conversions
GROUP BY Country
ORDER BY Total_Revenue DESC;
GO

-- بند 2 تقسيم التحويلات والايرادات حسب جهاز التحويل Conversion_Device
SELECT 
    Conversion_Device,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    COUNT(Conversion_ID) AS Total_Conversions,
    SUM(Revenue) AS Total_Revenue,
    CAST(AVG(Revenue) AS DECIMAL(10, 2)) AS Avg_Order_Value,
    CAST(AVG(CAST(Touch_Count AS DECIMAL(10, 2))) AS DECIMAL(10, 2)) AS Avg_Touchpoints
FROM Conversions
GROUP BY Conversion_Device
ORDER BY Total_Revenue DESC;
GO

-- بند 3 تحليل اداء مجموعات الاعلانات حسب نوع الجمهور Audience_Type المتاح في Ad_Groups
SELECT 
    ag.Audience_Type,
    ag.Device_Targeting,
    COUNT(DISTINCT ag.AdGroup_ID) AS AdGroups_Count,
    SUM(dp.Spend) AS Total_Spend,
    SUM(dp.Conversions) AS Total_Conversions,
    SUM(dp.Conversion_Value) AS Total_Conversion_Value,
    CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue
FROM Ad_Groups ag
LEFT JOIN Daily_Performance dp ON ag.AdGroup_ID = dp.AdGroup_ID
GROUP BY ag.Audience_Type, ag.Device_Targeting
ORDER BY Total_Spend DESC;
GO

-- بند 4 تقسيم العملاء الى شرائح حسب عدد التحويلات والايرادات
WITH CustomerStats AS (
    SELECT 
        Customer_ID,
        COUNT(Conversion_ID) AS Orders_Count,
        SUM(Revenue) AS Total_Revenue,
        AVG(CAST(Touch_Count AS DECIMAL(10, 2))) AS Avg_Touches
    FROM Conversions
    GROUP BY Customer_ID
)
SELECT 
    CASE 
        WHEN Orders_Count >= 3 AND Total_Revenue >= 3000 THEN 'VIP Champions'
        WHEN Orders_Count >= 2 THEN 'Repeat Customers'
        ELSE 'One-Time Buyers'
    END AS Customer_Segment,
    COUNT(Customer_ID) AS Customers_Count,
    SUM(Orders_Count) AS Total_Orders,
    SUM(Total_Revenue) AS Segment_Revenue,
    CAST(AVG(Total_Revenue) AS DECIMAL(10, 2)) AS Avg_Customer_Revenue,
    CAST(AVG(Avg_Touches) AS DECIMAL(10, 2)) AS Avg_Touchpoints
FROM CustomerStats
GROUP BY 
    CASE 
        WHEN Orders_Count >= 3 AND Total_Revenue >= 3000 THEN 'VIP Champions'
        WHEN Orders_Count >= 2 THEN 'Repeat Customers'
        ELSE 'One-Time Buyers'
    END
ORDER BY Segment_Revenue DESC;
GO

-- بند 5 تحديد اعلى 10 عملاء ذوي الايرادات الاعلى ومقارنة قنواتهم المفضلة
SELECT TOP 10
    c.Customer_ID,
    c.Country,
    COUNT(c.Conversion_ID) AS Total_Orders,
    SUM(c.Revenue) AS Total_Revenue,
    CAST(AVG(CAST(c.Touch_Count AS DECIMAL(10, 2))) AS DECIMAL(10, 2)) AS Avg_Touches,
    MAX(ch.Channel_Name) AS Primary_LastTouch_Channel
FROM Conversions c
LEFT JOIN Channels ch ON c.Last_Touch_Channel_ID = ch.Channel_ID
GROUP BY c.Customer_ID, c.Country
ORDER BY Total_Revenue DESC;
GO
