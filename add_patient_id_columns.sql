-- ============================================
-- QUICK FIX: Check and Update scan_reports/diet_plans
-- ============================================

-- 1. Check scan_reports structure
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'scan_reports'
ORDER BY ordinal_position;

-- 2. Check diet_plans structure
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'diet_plans'
ORDER BY ordinal_position;

-- 3. If they have user_id instead of patient_id, add patient_id column
-- (Only run this if scan_reports has user_id but no patient_id)

ALTER TABLE scan_reports 
ADD COLUMN IF NOT EXISTS patient_id VARCHAR(20);

ALTER TABLE diet_plans
ADD COLUMN IF NOT EXISTS patient_id VARCHAR(20);

-- 4. Populate patient_id from user_profiles
UPDATE scan_reports sr
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE sr.user_id = up.user_id
AND sr.patient_id IS NULL;

UPDATE diet_plans dp
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE dp.user_id = up.user_id
AND dp.patient_id IS NULL;

-- 5. Verify
SELECT COUNT(*) as scan_reports_with_patient_id
FROM scan_reports
WHERE patient_id IS NOT NULL;

SELECT COUNT(*) as diet_plans_with_patient_id
FROM diet_plans  
WHERE patient_id IS NOT NULL;
