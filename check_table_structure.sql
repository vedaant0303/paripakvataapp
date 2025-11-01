-- ============================================
-- CHECK SCAN_REPORTS TABLE STRUCTURE
-- ============================================

-- Check what columns scan_reports has
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'scan_reports'
ORDER BY ordinal_position;

-- Check what columns diet_plans has
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'diet_plans'
ORDER BY ordinal_position;

-- Show sample data from scan_reports
SELECT * FROM scan_reports LIMIT 3;

-- Show sample data from diet_plans
SELECT * FROM diet_plans LIMIT 3;
