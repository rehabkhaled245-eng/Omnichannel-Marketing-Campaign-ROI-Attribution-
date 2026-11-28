USE AdPulse_BI;
GO

-- بند 1 انشاء فيو الملخص التنفيذي لكروت المؤشرات الرئيسية في Power BI
CREATE OR ALTER VIEW vw_PBI_Executive_Summary AS
WITH SpendCTE AS (
    SELECT 
        SUM(Spend) AS Total_Spend,
        SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
        SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks,
        SUM(Conversions) AS Daily_Conversions,
        SUM(Conversion_Value) AS Daily_Conversion_Value
    FROM Daily_Performance
),
RevCTE AS (
    SELECT 
        COUNT(Conversion_ID) AS Total_Orders,
        COUNT(DISTINCT Customer_ID) AS Total_Customers,
        SUM(Revenue) AS Total_Attributed_Revenue,
        AVG(CAST(Touch_Count AS DECIMAL(10, 2))) AS Avg_Touches
    FROM Conversions
)
SELECT 
    s.Total_Spend,
    s.Total_Impressions,
    s.Total_Clicks,
    s.Daily_Conversions,
    s.Daily_Conversion_Value,
    r.Total_Orders,
    r.Total_Customers,
    r.Total_Attributed_Revenue,
    CAST(r.Avg_Touches AS DECIMAL(10, 2)) AS Avg_Touches,
    CAST(s.Total_Clicks * 100.0 / NULLIF(s.Total_Impressions, 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(s.Total_Spend / NULLIF(s.Total_Clicks, 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(s.Total_Spend / NULLIF(r.Total_Orders, 0) AS DECIMAL(10, 2)) AS CPA,
    CAST(r.Total_Attributed_Revenue / NULLIF(s.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROAS,
    CAST((r.Total_Attributed_Revenue - s.Total_Spend) * 100.0 / NULLIF(s.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROI_Pct
FROM SpendCTE s
CROSS JOIN RevCTE r;
GO

-- بند 2 انشاء فيوز الابعاد النظيفة لعلاقات Power BI بدون الاعمدة التقنية
CREATE OR ALTER VIEW vw_PBI_Dim_Channels AS
SELECT Channel_ID, Channel_Name, Channel_Type, Platform, Channel_Group
FROM Channels;
GO

CREATE OR ALTER VIEW vw_PBI_Dim_Campaigns AS
SELECT Campaign_ID, Campaign_Name, Channel_ID, Objective, Target_Country, Target_Audience, Start_Date, End_Date, Planned_Budget, Campaign_Status
FROM Campaigns;
GO

-- بند 3 اختبار تطابق الاجماليات والتأكد من عدم تكرار الصفوف
SELECT 
    'Total Spend Check' AS Metric_Name,
    (SELECT SUM(Spend) FROM Daily_Performance) AS Source_Table_Total,
    (SELECT Total_Spend FROM vw_PBI_Executive_Summary) AS PBI_Summary_Total
UNION ALL
SELECT 
    'Total Revenue Check' AS Metric_Name,
    (SELECT SUM(Revenue) FROM Conversions) AS Source_Table_Total,
    (SELECT Total_Attributed_Revenue FROM vw_PBI_Executive_Summary) AS PBI_Summary_Total
UNION ALL
SELECT 
    'Total Conversions Check' AS Metric_Name,
    (SELECT COUNT(Conversion_ID) FROM Conversions) AS Source_Table_Total,
    (SELECT Total_Orders FROM vw_PBI_Executive_Summary) AS PBI_Summary_Total;
GO
