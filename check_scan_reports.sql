-- Check scan_reports table for data and patient_id column

-- 1. Check if patient_id column exists
SELECT 
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'scan_reports'
AND column_name = 'patient_id';

-- 2. Count total records
SELECT 
    COUNT(*) as total_scan_reports,
    COUNT(user_id) as records_with_user_id,
    COUNT(patient_id) as records_with_patient_id
FROM scan_reports;

-- 3. First check what columns exist in scan_reports
SELECT 
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'scan_reports'
ORDER BY ordinal_position;

-- 4. Show all scan_reports data (if any exists)
SELECT *
FROM scan_reports
ORDER BY created_at DESC
LIMIT 10;

-- 5. Check which patients have scan reports
SELECT 
    sr.patient_id,
    up.full_name,
    COUNT(*) as number_of_scans
FROM scan_reports sr
LEFT JOIN user_profiles up ON sr.patient_id = up.patient_unique_id
GROUP BY sr.patient_id, up.full_name
ORDER BY number_of_scans DESC;
