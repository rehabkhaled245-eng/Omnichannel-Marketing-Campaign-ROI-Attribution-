-- المرحلة الخامسة الجزء الثاني حساب المؤشرات الفعلية باستخدام Revenue من جدول التحويلات
USE AdPulse_BI;
GO

-- توثيق وحساب ROAS و ROI الحقيقي بناء على الايراد الفعلي المنسوب بدون دمج المصادر
WITH SpendTotal AS (
    SELECT 
        SUM(Spend) AS Total_Spend,
        SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks
    FROM Daily_Performance
),
RevenueTotal AS (
    SELECT 
        COUNT(Conversion_ID) AS Actual_Conversions,
        SUM(Revenue) AS Actual_Revenue
    FROM Conversions
)
SELECT 
    'Attributed_CRM_Revenue_Summary' AS Revenue_Definition,
    s.Total_Spend,
    r.Actual_Conversions,
    r.Actual_Revenue,
    -- حساب تكلفة التحويل الفعلي والعائد الحقيقي على الانفاق والاستثمار
    CAST(s.Total_Spend / NULLIF(r.Actual_Conversions, 0) AS DECIMAL(10, 2)) AS Actual_CPA,
    CAST(r.Actual_Revenue / NULLIF(s.Total_Spend, 0) AS DECIMAL(10, 2)) AS Actual_ROAS,
    CAST((r.Actual_Revenue - s.Total_Spend) * 100.0 / NULLIF(s.Total_Spend, 0) AS DECIMAL(10, 2)) AS Actual_ROI_Pct,
    CAST(r.Actual_Conversions * 100.0 / NULLIF(s.Total_Clicks, 0) AS DECIMAL(10, 2)) AS Actual_Conversion_Rate_Pct
FROM SpendTotal s
CROSS JOIN RevenueTotal r;
GO