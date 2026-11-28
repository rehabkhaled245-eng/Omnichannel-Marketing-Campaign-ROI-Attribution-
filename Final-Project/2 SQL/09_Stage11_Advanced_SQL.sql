USE AdPulse_BI;
GO

-- بند 1 استخدام CTE و Window Functions (RANK و DENSE_RANK و SUM OVER) و CASE WHEN
WITH CampaignRankings AS (
    SELECT 
        c.Campaign_Name,
        ch.Channel_Name,
        c.Objective,
        SUM(dp.Spend) AS Actual_Spend,
        SUM(dp.Conversions) AS Total_Conversions,
        CAST(SUM(dp.Conversion_Value) / NULLIF(SUM(dp.Spend), 0) AS DECIMAL(10, 2)) AS ROAS_DailyValue
    FROM Campaigns c
    JOIN Channels ch ON c.Channel_ID = ch.Channel_ID
    JOIN Daily_Performance dp ON c.Campaign_ID = dp.Campaign_ID
    GROUP BY c.Campaign_Name, ch.Channel_Name, c.Objective
    HAVING SUM(dp.Spend) > 0
)
SELECT 
    Campaign_Name,
    Channel_Name,
    Objective,
    Actual_Spend,
    Total_Conversions,
    ROAS_DailyValue,
    RANK() OVER (ORDER BY ROAS_DailyValue DESC) AS Overall_ROAS_Rank,
    DENSE_RANK() OVER (PARTITION BY Channel_Name ORDER BY Total_Conversions DESC) AS Channel_Conv_Rank,
    SUM(Actual_Spend) OVER (PARTITION BY Channel_Name) AS Channel_Total_Spend,
    CASE 
        WHEN ROAS_DailyValue >= 50.0 THEN 'Top Performer'
        WHEN ROAS_DailyValue >= 15.0 THEN 'Good Performer'
        ELSE 'Needs Optimization'
    END AS Campaign_Tier
FROM CampaignRankings
ORDER BY Overall_ROAS_Rank;
GO

-- بند 2 استخدام LAG و LEAD والاجمالي التراكمي SUM OVER لمقارنة الشهور
WITH MonthlySpend AS (
    SELECT FORMAT([Date], 'yyyy-MM') AS Year_Month, SUM(Spend) AS Total_Spend
    FROM Daily_Performance WHERE [Date] IS NOT NULL
    GROUP BY FORMAT([Date], 'yyyy-MM')
),
MonthlyRev AS (
    SELECT FORMAT(Conversion_Date, 'yyyy-MM') AS Year_Month, SUM(Revenue) AS Attributed_Revenue
    FROM Conversions WHERE Conversion_Date IS NOT NULL
    GROUP BY FORMAT(Conversion_Date, 'yyyy-MM')
)
SELECT 
    s.Year_Month,
    s.Total_Spend,
    LAG(s.Total_Spend) OVER (ORDER BY s.Year_Month) AS Previous_Month_Spend,
    LEAD(s.Total_Spend) OVER (ORDER BY s.Year_Month) AS Next_Month_Spend,
    r.Attributed_Revenue,
    SUM(r.Attributed_Revenue) OVER (ORDER BY s.Year_Month ROWS UNBOUNDED PRECEDING) AS Cumulative_Revenue,
    CAST(r.Attributed_Revenue / NULLIF(s.Total_Spend, 0) AS DECIMAL(10, 2)) AS ROAS_Attributed
FROM MonthlySpend s
LEFT JOIN MonthlyRev r ON s.Year_Month = r.Year_Month
ORDER BY s.Year_Month;
GO

-- بند 3 استخدام Subquery وتواريخ ديناميكية Dynamic Date Parameters للتقارير
DECLARE @StartDate DATE = '2025-07-01';
DECLARE @EndDate   DATE = '2025-12-31';

SELECT 
    ch.Channel_Name,
    SUM(dp.Spend) AS HalfYear_Spend,
    SUM(dp.Clicks) AS HalfYear_Clicks,
    SUM(dp.Conversions) AS HalfYear_Conversions
FROM Daily_Performance dp
JOIN Channels ch ON dp.Channel_ID = ch.Channel_ID
WHERE dp.[Date] BETWEEN @StartDate AND @EndDate
GROUP BY ch.Channel_Name
HAVING SUM(dp.Spend) > (
    SELECT AVG(ChannelSpend) 
    FROM (
        SELECT SUM(Spend) AS ChannelSpend 
        FROM Daily_Performance 
        WHERE [Date] BETWEEN @StartDate AND @EndDate 
        GROUP BY Channel_ID
    ) AS AvgSub
)
ORDER BY HalfYear_Spend DESC;
GO
