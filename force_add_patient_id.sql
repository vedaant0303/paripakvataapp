-- ============================================
-- FORCE ADD patient_id COLUMNS (COMPLETE SOLUTION)
-- ============================================

-- 1. Drop columns if they exist (to start fresh)
ALTER TABLE scan_reports DROP COLUMN IF EXISTS patient_id CASCADE;
ALTER TABLE diet_plans DROP COLUMN IF EXISTS patient_id CASCADE;

-- 2. Add patient_id columns (VARCHAR to match patient_unique_id)
ALTER TABLE scan_reports 
ADD COLUMN patient_id VARCHAR(20);

ALTER TABLE diet_plans
ADD COLUMN patient_id VARCHAR(20);

-- 3. Create function to auto-populate patient_id from user_profiles
CREATE OR REPLACE FUNCTION update_patient_id_from_user()
RETURNS TRIGGER AS $$
BEGIN
    -- Get patient_unique_id from user_profiles and set it
    SELECT patient_unique_id INTO NEW.patient_id
    FROM user_profiles
    WHERE user_id = NEW.user_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 4. Create triggers to auto-populate patient_id on INSERT
DROP TRIGGER IF EXISTS set_patient_id_on_scan_report ON scan_reports;
CREATE TRIGGER set_patient_id_on_scan_report
    BEFORE INSERT ON scan_reports
    FOR EACH ROW
    EXECUTE FUNCTION update_patient_id_from_user();

DROP TRIGGER IF EXISTS set_patient_id_on_diet_plan ON diet_plans;
CREATE TRIGGER set_patient_id_on_diet_plan
    BEFORE INSERT ON diet_plans
    FOR EACH ROW
    EXECUTE FUNCTION update_patient_id_from_user();

-- 5. Populate patient_id for existing records
UPDATE scan_reports sr
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE sr.user_id = up.user_id;

UPDATE diet_plans dp
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE dp.user_id = up.user_id;

-- 6. Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_scan_reports_patient_id ON scan_reports(patient_id);
CREATE INDEX IF NOT EXISTS idx_diet_plans_patient_id ON diet_plans(patient_id);

-- 7. Verify columns were added
SELECT 'scan_reports' as table_name, column_name, data_type
FROM information_schema.columns
WHERE table_name = 'scan_reports'
AND column_name = 'patient_id'
UNION ALL
SELECT 'diet_plans' as table_name, column_name, data_type
FROM information_schema.columns
WHERE table_name = 'diet_plans'
AND column_name = 'patient_id';

-- 8. Show summary
SELECT 
    'scan_reports' as table_name,
    COUNT(*) as total_records,
    COUNT(patient_id) as records_with_patient_id
FROM scan_reports
UNION ALL
SELECT 
    'diet_plans' as table_name,
    COUNT(*) as total_records,
    COUNT(patient_id) as records_with_patient_id
FROM diet_plans;
