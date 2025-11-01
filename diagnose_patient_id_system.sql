-- =========================================
-- DIAGNOSE PATIENT ID SYSTEM
-- =========================================
-- This script checks if the patient ID system is working
-- =========================================

-- 1. Check if user_profiles table has patient_unique_id column
SELECT 
    column_name, 
    data_type, 
    column_default
FROM information_schema.columns
WHERE table_name = 'user_profiles' 
AND column_name = 'patient_unique_id';

-- 2. Check if the trigger function exists
SELECT 
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_name IN ('generate_patient_unique_id', 'set_patient_unique_id')
AND routine_schema = 'public';

-- 3. Check if the trigger exists on user_profiles table
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement
FROM information_schema.triggers
WHERE event_object_table = 'user_profiles'
AND trigger_name = 'trigger_set_patient_unique_id';

-- 4. Check existing patients and their IDs
SELECT 
    id,
    email,
    name,
    patient_unique_id,
    created_at
FROM user_profiles
ORDER BY created_at DESC
LIMIT 10;

-- 5. Count patients with and without IDs
SELECT 
    COUNT(*) as total_patients,
    COUNT(patient_unique_id) as patients_with_id,
    COUNT(*) - COUNT(patient_unique_id) as patients_without_id
FROM user_profiles;

-- =========================================
-- SUMMARY
-- =========================================
DO $$
DECLARE
    col_exists BOOLEAN;
    func_exists BOOLEAN;
    trigger_exists BOOLEAN;
    patients_without_id INT;
BEGIN
    -- Check column
    SELECT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'user_profiles' 
        AND column_name = 'patient_unique_id'
    ) INTO col_exists;
    
    -- Check function
    SELECT EXISTS (
        SELECT 1 FROM information_schema.routines
        WHERE routine_name = 'set_patient_unique_id'
    ) INTO func_exists;
    
    -- Check trigger
    SELECT EXISTS (
        SELECT 1 FROM information_schema.triggers
        WHERE trigger_name = 'trigger_set_patient_unique_id'
    ) INTO trigger_exists;
    
    -- Count patients without ID
    SELECT COUNT(*) - COUNT(patient_unique_id)
    FROM user_profiles
    INTO patients_without_id;
    
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '📊 PATIENT ID SYSTEM DIAGNOSIS';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    
    IF col_exists THEN
        RAISE NOTICE '✅ patient_unique_id column EXISTS';
    ELSE
        RAISE NOTICE '❌ patient_unique_id column MISSING';
    END IF;
    
    IF func_exists THEN
        RAISE NOTICE '✅ Trigger function EXISTS';
    ELSE
        RAISE NOTICE '❌ Trigger function MISSING';
    END IF;
    
    IF trigger_exists THEN
        RAISE NOTICE '✅ Trigger EXISTS on user_profiles';
    ELSE
        RAISE NOTICE '❌ Trigger MISSING on user_profiles';
    END IF;
    
    RAISE NOTICE '';
    RAISE NOTICE '📈 Patient Statistics:';
    RAISE NOTICE '   Patients without ID: %', patients_without_id;
    RAISE NOTICE '';
    
    IF NOT col_exists OR NOT func_exists OR NOT trigger_exists THEN
        RAISE NOTICE '❌ PATIENT ID SYSTEM NOT CONFIGURED!';
        RAISE NOTICE '';
        RAISE NOTICE '🔧 Action Required:';
        RAISE NOTICE '   Run: fix_patient_id_system_complete.sql';
    ELSIF patients_without_id > 0 THEN
        RAISE NOTICE '⚠️  Some patients missing IDs!';
        RAISE NOTICE '';
        RAISE NOTICE '🔧 Action Required:';
        RAISE NOTICE '   Run: generate_existing_patient_ids.sql';
    ELSE
        RAISE NOTICE '✅ PATIENT ID SYSTEM WORKING CORRECTLY!';
        RAISE NOTICE '';
        RAISE NOTICE '📧 If emails not arriving:';
        RAISE NOTICE '   1. Check spam folder';
        RAISE NOTICE '   2. Verify Gmail app password in code';
        RAISE NOTICE '   3. Check Flutter console for email errors';
    END IF;
    
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
END $$;
