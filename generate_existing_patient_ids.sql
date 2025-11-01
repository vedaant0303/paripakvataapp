-- ============================================
-- GENERATE PT IDs FOR EXISTING PATIENTS
-- ============================================
-- This will add Patient IDs to all existing users who don't have one

-- 1. Update existing patients who don't have patient_unique_id
UPDATE user_profiles
SET patient_unique_id = 'PT' || 
    substr(md5(random()::text || user_id::text), 1, 8)
WHERE patient_unique_id IS NULL;

-- 2. Ensure all IDs are unique (just in case)
DO $$
DECLARE
    rec RECORD;
    new_id VARCHAR(20);
BEGIN
    FOR rec IN 
        SELECT user_id, patient_unique_id 
        FROM user_profiles 
        WHERE patient_unique_id IS NOT NULL
    LOOP
        -- Check for duplicates
        WHILE EXISTS (
            SELECT 1 FROM user_profiles 
            WHERE patient_unique_id = rec.patient_unique_id 
            AND user_id != rec.user_id
        ) LOOP
            -- Generate new unique ID
            new_id := 'PT' || substr(md5(random()::text || rec.user_id::text), 1, 8);
            UPDATE user_profiles 
            SET patient_unique_id = new_id 
            WHERE user_id = rec.user_id;
            rec.patient_unique_id := new_id;
        END LOOP;
    END LOOP;
END $$;

-- 3. Verify all patients now have IDs
SELECT 
    COUNT(*) as total_patients,
    COUNT(patient_unique_id) as patients_with_id,
    COUNT(*) - COUNT(patient_unique_id) as patients_without_id
FROM user_profiles;

-- 4. Show sample of generated IDs
SELECT email, patient_unique_id, created_at
FROM user_profiles
ORDER BY created_at DESC
LIMIT 10;
