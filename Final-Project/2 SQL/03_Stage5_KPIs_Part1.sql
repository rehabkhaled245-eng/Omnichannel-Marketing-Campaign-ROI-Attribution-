-- المرحلة الخامسة الجزء الاول حساب المؤشرات الاساسية من جدول الاداء اليومي
USE AdPulse_BI;
GO

-- حساب المؤشرات الاجمالية باستخدام Conversion_Value بدون متوسط نسب الصفوف
SELECT 
    'Daily_Performance_Summary' AS Data_Source,
    SUM(Spend) AS Total_Spend,
    SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
    SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks,
    SUM(Conversions) AS Total_Conversions,
    SUM(Conversion_Value) AS Total_Conversion_Value,
    -- حساب النسب المئوية والمؤشرات مع مراعاة القسمة على صفر
    CAST(SUM(Clicks) * 100.0 / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(SUM(Spend) / NULLIF(SUM(Clicks), 0) AS DECIMAL(10, 2)) AS CPC,
    CAST(SUM(Spend) / NULLIF(SUM(Conversions), 0) AS DECIMAL(10, 2)) AS CPA,
    CAST(SUM(Conversion_Value) / NULLIF(SUM(Spend), 0) AS DECIMAL(10, 2)) AS ROAS_ConversionValue,
    CAST((SUM(Conversion_Value) - SUM(Spend)) * 100.0 / NULLIF(SUM(Spend), 0) AS DECIMAL(10, 2)) AS ROI_ConversionValue_Pct,
    CAST(SUM(Conversions) * 100.0 / NULLIF(SUM(Clicks), 0) AS DECIMAL(10, 2)) AS Conversion_Rate_Pct
FROM Daily_Performance;
GO
