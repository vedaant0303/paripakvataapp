-- =========================================
-- FIX PATIENT ID SYSTEM - COMPLETE SETUP
-- =========================================
-- This script ensures patient ID generation works properly
-- =========================================

-- 1. Add patient_unique_id column if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'user_profiles' 
        AND column_name = 'patient_unique_id'
    ) THEN
        ALTER TABLE user_profiles 
        ADD COLUMN patient_unique_id VARCHAR(20) UNIQUE;
        
        RAISE NOTICE '✅ Added patient_unique_id column';
    ELSE
        RAISE NOTICE 'ℹ️  patient_unique_id column already exists';
    END IF;
END $$;

-- 2. Create function to generate unique patient ID
CREATE OR REPLACE FUNCTION generate_patient_unique_id()
RETURNS VARCHAR AS $$
DECLARE
    new_id VARCHAR(20);
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result TEXT := 'PT';
    i INTEGER;
BEGIN
    -- Generate PT + 8 random characters
    FOR i IN 1..8 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    END LOOP;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- 3. Create trigger function
CREATE OR REPLACE FUNCTION set_patient_unique_id()
RETURNS TRIGGER AS $$
BEGIN
    -- Only set if NULL
    IF NEW.patient_unique_id IS NULL THEN
        NEW.patient_unique_id := generate_patient_unique_id();
        
        -- Ensure uniqueness
        WHILE EXISTS (
            SELECT 1 FROM user_profiles 
            WHERE patient_unique_id = NEW.patient_unique_id
        ) LOOP
            NEW.patient_unique_id := generate_patient_unique_id();
        END LOOP;
        
        RAISE NOTICE 'Generated Patient ID: %', NEW.patient_unique_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 4. Drop old trigger if exists
DROP TRIGGER IF EXISTS trigger_set_patient_unique_id ON user_profiles;

-- 5. Create new trigger
CREATE TRIGGER trigger_set_patient_unique_id
BEFORE INSERT ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION set_patient_unique_id();

-- 6. Generate IDs for existing patients who don't have one
DO $$
DECLARE
    patient_record RECORD;
    new_id VARCHAR(20);
BEGIN
    -- Loop through patients without IDs
    FOR patient_record IN 
        SELECT user_id, email FROM user_profiles WHERE patient_unique_id IS NULL
    LOOP
        -- Generate unique ID using the same function
        new_id := generate_patient_unique_id();
        
        -- Ensure uniqueness
        WHILE EXISTS (
            SELECT 1 FROM user_profiles 
            WHERE patient_unique_id = new_id
        ) LOOP
            new_id := generate_patient_unique_id();
        END LOOP;
        
        -- Update the patient
        UPDATE user_profiles 
        SET patient_unique_id = new_id 
        WHERE user_id = patient_record.user_id;
        
        RAISE NOTICE 'Generated ID for patient %: %', patient_record.email, new_id;
    END LOOP;
END $$;

-- 7. Create index for better performance
CREATE INDEX IF NOT EXISTS idx_user_profiles_patient_id 
ON user_profiles(patient_unique_id);

-- 8. Verify setup
DO $$
DECLARE
    total_patients INT;
    patients_with_id INT;
    patients_without_id INT;
BEGIN
    SELECT 
        COUNT(*),
        COUNT(patient_unique_id),
        COUNT(*) - COUNT(patient_unique_id)
    INTO total_patients, patients_with_id, patients_without_id
    FROM user_profiles;
    
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ PATIENT ID SYSTEM SETUP COMPLETE!';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE '📊 Statistics:';
    RAISE NOTICE '   Total Patients: %', total_patients;
    RAISE NOTICE '   Patients with ID: %', patients_with_id;
    RAISE NOTICE '   Patients without ID: %', patients_without_id;
    RAISE NOTICE '';
    
    IF patients_without_id = 0 THEN
        RAISE NOTICE '✅ All patients have unique IDs!';
    ELSE
        RAISE NOTICE '⚠️  Some patients still missing IDs';
        RAISE NOTICE '   Run this script again';
    END IF;
    
    RAISE NOTICE '';
    RAISE NOTICE '🎯 What happens now:';
    RAISE NOTICE '   1. New signups auto-generate PT ID';
    RAISE NOTICE '   2. App fetches the ID after signup';
    RAISE NOTICE '   3. Email is sent with the ID';
    RAISE NOTICE '';
    RAISE NOTICE '📧 If email not received:';
    RAISE NOTICE '   - Check spam/junk folder';
    RAISE NOTICE '   - Check Flutter console for errors';
    RAISE NOTICE '   - Verify Gmail app password is correct';
    RAISE NOTICE '   - Patient ID still visible in app after signup';
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
END $$;

-- 9. Show sample of patient IDs
SELECT 
    email,
    full_name,
    patient_unique_id,
    created_at
FROM user_profiles
ORDER BY created_at DESC
LIMIT 5;
