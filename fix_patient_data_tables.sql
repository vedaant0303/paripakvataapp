-- ============================================
-- FIX PATIENT DATA VISIBILITY FOR DOCTORS
-- ============================================
-- This SQL ensures scan_reports and womens_diet_plans have patient_id columns
-- and are properly linked to user_profiles

-- 0. Drop ALL existing triggers on these tables (to prevent conflicts)
DO $$ 
DECLARE
    r RECORD;
BEGIN
    -- Drop all triggers on scan_reports
    FOR r IN (SELECT tgname FROM pg_trigger WHERE tgrelid = 'scan_reports'::regclass) LOOP
        EXECUTE 'DROP TRIGGER IF EXISTS ' || r.tgname || ' ON scan_reports CASCADE';
    END LOOP;
    
    -- Drop all triggers on womens_diet_plans
    FOR r IN (SELECT tgname FROM pg_trigger WHERE tgrelid = 'womens_diet_plans'::regclass) LOOP
        EXECUTE 'DROP TRIGGER IF EXISTS ' || r.tgname || ' ON womens_diet_plans CASCADE';
    END LOOP;
END $$;

-- 1. Add patient_id column to scan_reports (if not exists)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'scan_reports' AND column_name = 'patient_id'
    ) THEN
        ALTER TABLE scan_reports ADD COLUMN patient_id VARCHAR(20);
    END IF;
END $$;

-- 2. Add patient_id column to womens_diet_plans (if not exists)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'womens_diet_plans' AND column_name = 'patient_id'
    ) THEN
        ALTER TABLE womens_diet_plans ADD COLUMN patient_id VARCHAR(20);
    END IF;
END $$;

-- 3. Populate patient_id for existing scan_reports
UPDATE scan_reports sr
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE sr.user_id = up.user_id
AND sr.patient_id IS NULL;

-- 4. Populate patient_id for existing womens_diet_plans
UPDATE womens_diet_plans wdp
SET patient_id = up.patient_unique_id
FROM user_profiles up
WHERE wdp.user_id = up.user_id
AND wdp.patient_id IS NULL;

-- 5. Create trigger function (if not exists)
CREATE OR REPLACE FUNCTION update_patient_id_from_user()
RETURNS TRIGGER AS $$
BEGIN
    -- Get patient_unique_id from user_profiles
    SELECT patient_unique_id INTO NEW.patient_id
    FROM user_profiles
    WHERE user_id = NEW.user_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 6. Create trigger for scan_reports
DROP TRIGGER IF EXISTS set_patient_id_on_scan_report ON scan_reports;
CREATE TRIGGER set_patient_id_on_scan_report
    BEFORE INSERT ON scan_reports
    FOR EACH ROW
    EXECUTE FUNCTION update_patient_id_from_user();

-- 7. Create trigger for womens_diet_plans
DROP TRIGGER IF EXISTS set_patient_id_on_diet_plan ON womens_diet_plans;
CREATE TRIGGER set_patient_id_on_diet_plan
    BEFORE INSERT ON womens_diet_plans
    FOR EACH ROW
    EXECUTE FUNCTION update_patient_id_from_user();

-- 8. Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_scan_reports_patient_id ON scan_reports(patient_id);
CREATE INDEX IF NOT EXISTS idx_scan_reports_user_id ON scan_reports(user_id);
CREATE INDEX IF NOT EXISTS idx_womens_diet_plans_patient_id ON womens_diet_plans(patient_id);
CREATE INDEX IF NOT EXISTS idx_womens_diet_plans_user_id ON womens_diet_plans(user_id);

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Check if columns exist
SELECT 
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name IN ('scan_reports', 'womens_diet_plans')
AND column_name = 'patient_id'
ORDER BY table_name;

-- Check data in tables
SELECT 
    'scan_reports' as table_name,
    COUNT(*) as total_records,
    COUNT(user_id) as records_with_user_id,
    COUNT(patient_id) as records_with_patient_id
FROM scan_reports
UNION ALL
SELECT 
    'womens_diet_plans' as table_name,
    COUNT(*) as total_records,
    COUNT(user_id) as records_with_user_id,
    COUNT(patient_id) as records_with_patient_id
FROM womens_diet_plans;

-- Show sample data (if any exists)
SELECT 
    'scan_reports' as source,
    user_id,
    patient_id,
    created_at
FROM scan_reports
ORDER BY created_at DESC
LIMIT 5;

SELECT 
    'womens_diet_plans' as source,
    user_id,
    patient_id,
    created_at
FROM womens_diet_plans
ORDER BY created_at DESC
LIMIT 5;
