USE AdPulse_BI;
GO

-- 1. تصحيح منصة Instagram Ads إلى Meta
UPDATE Channels
SET Platform = 'Meta'
WHERE Channel_ID = 3 AND Channel_Name = 'Instagram Ads';

-- 2. توحيد حالة الحروف في أسماء القنوات
UPDATE Channels SET Channel_Name = 'Google Ads' WHERE Channel_ID = 1;
UPDATE Channels SET Channel_Name = 'Facebook Ads' WHERE Channel_ID = 2;

-- 3. توحيد حالة الحروف في حالة الحملة (Campaign_Status)
UPDATE Campaigns
SET Campaign_Status = UPPER(LEFT(LTRIM(RTRIM(Campaign_Status)), 1)) + LOWER(SUBSTRING(LTRIM(RTRIM(Campaign_Status)), 2, LEN(Campaign_Status)))
WHERE Campaign_Status IS NOT NULL;

-- 4. تنظيف التواريخ الوهمية (1900-01-01) وتحويلها إلى NULL
UPDATE Daily_Performance SET [Date] = NULL WHERE [Date] = '1900-01-01';
UPDATE Conversions SET Conversion_Date = NULL WHERE Conversion_Date = '1900-01-01';
UPDATE Touchpoints SET Touch_Date = NULL WHERE Touch_Date = '1900-01-01';
GO

-- 5. عرض جدول القنوات بعد التنظيف للتأكد
SELECT Channel_ID, Channel_Name, Channel_Type, Platform, Channel_Group 
FROM Channels;
