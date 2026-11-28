USE AdPulse_BI;
GO

-- بند 1 جدول التوصيات الاستراتيجية للقنوات واعادة توزيع الميزانية
WITH ChannelSpend AS (
    SELECT 
        Channel_ID,
        SUM(Spend) AS Total_Spend,
        SUM(CAST(Impressions AS BIGINT)) AS Total_Impressions,
        SUM(CAST(Clicks AS BIGINT)) AS Total_Clicks
    FROM Daily_Performance
    GROUP BY Channel_ID
),
ChannelRev AS (
    SELECT 
        Last_Touch_Channel_ID AS Channel_ID,
        COUNT(Conversion_ID) AS LastTouch_Conversions,
        SUM(Revenue) AS LastTouch_Revenue
    FROM Conversions
    GROUP BY Last_Touch_Channel_ID
),
ChannelFirst AS (
    SELECT 
        First_Touch_Channel_ID AS Channel_ID,
        COUNT(Conversion_ID) AS FirstTouch_Conversions
    FROM Conversions
    GROUP BY First_Touch_Channel_ID
)
SELECT 
    ch.Channel_Name,
    ch.Platform,
    cs.Total_Spend,
    CAST(cs.Total_Clicks * 100.0 / NULLIF(cs.Total_Impressions, 0) AS DECIMAL(10, 2)) AS CTR_Pct,
    CAST(cr.LastTouch_Revenue / NULLIF(cs.Total_Spend, 0) AS DECIMAL(10, 2)) AS Actual_ROAS,
    CAST((cr.LastTouch_Revenue - cs.Total_Spend) * 100.0 / NULLIF(cs.Total_Spend, 0) AS DECIMAL(10, 2)) AS Actual_ROI_Pct,
    CASE 
        WHEN cf.FirstTouch_Conversions > cr.LastTouch_Conversions THEN 'Discovery / Awareness'
        ELSE 'Closer / Conversion'
    END AS Funnel_Role,
    CASE 
        WHEN (cr.LastTouch_Revenue / NULLIF(cs.Total_Spend, 0)) >= 10.0 THEN 'Owned/Organic Winner: Maximize CRM & SEO workflows'
        WHEN (cr.LastTouch_Revenue / NULLIF(cs.Total_Spend, 0)) >= 1.2 THEN 'Scale Up: Increase budget by 20% from low-ROAS channels'
        WHEN (cr.LastTouch_Revenue / NULLIF(cs.Total_Spend, 0)) >= 1.0 THEN 'Optimize: Improve ad creatives & audience targeting'
        ELSE 'Cut Budget: Reduce spend by 40% & reallocate to Google Ads'
    END AS Actionable_Recommendation
FROM Channels ch
LEFT JOIN ChannelSpend cs ON ch.Channel_ID = cs.Channel_ID
LEFT JOIN ChannelRev cr ON ch.Channel_ID = cr.Channel_ID
LEFT JOIN ChannelFirst cf ON ch.Channel_ID = cf.Channel_ID
ORDER BY Actual_ROAS DESC;
GO

-- بند 2 تحديد الحملات التي تجاوزت الميزانية المخططة وتحتاج مراجعة فورية
SELECT TOP 15
    c.Campaign_Name,
    ch.Channel_Name,
    c.Campaign_Status,
    c.Planned_Budget,
    SUM(dp.Spend) AS Actual_Spend,
    (c.Planned_Budget - SUM(dp.Spend)) AS Budget_Overrun,
    CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue,
    CASE 
        WHEN SUM(dp.Spend) > c.Planned_Budget AND (SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0)) < 5.0 THEN 'CRITICAL: Over Budget & Weak Return - Pause Immediately'
        WHEN SUM(dp.Spend) > c.Planned_Budget THEN 'WARNING: Exceeded Planned Budget - Apply Daily Spend Cap'
        ELSE 'HEALTHY: Within Budget'
    END AS Budget_Control_Action
FROM Campaigns c
JOIN Channels ch ON c.Channel_ID = ch.Channel_ID
JOIN Daily_Performance dp ON c.Campaign_ID = dp.Campaign_ID
GROUP BY c.Campaign_Name, ch.Channel_Name, c.Campaign_Status, c.Planned_Budget
ORDER BY Budget_Overrun ASC;
GO
