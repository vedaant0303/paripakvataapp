-- ============================================
-- FIX DOCTOR_PATIENTS FOREIGN KEY TO USER_PROFILES
-- ============================================

-- 1. Check current foreign keys on doctor_patients table
SELECT
    tc.constraint_name, 
    tc.constraint_type,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
WHERE tc.table_name = 'doctor_patients' 
AND tc.constraint_type = 'FOREIGN KEY';

-- 2. Add foreign key constraint from doctor_patients.patient_id to user_profiles.user_id
ALTER TABLE doctor_patients
ADD CONSTRAINT doctor_patients_patient_id_fkey 
FOREIGN KEY (patient_id) 
REFERENCES user_profiles(user_id) 
ON DELETE CASCADE;

-- 3. Verify the constraint was created
SELECT
    tc.constraint_name, 
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
WHERE tc.table_name = 'doctor_patients' 
AND tc.constraint_type = 'FOREIGN KEY';

-- 4. Test query to see if relationship works
SELECT 
    dp.*,
    up.user_id,
    up.full_name,
    up.patient_unique_id
FROM doctor_patients dp
INNER JOIN user_profiles up ON dp.patient_id = up.user_id
LIMIT 5;
