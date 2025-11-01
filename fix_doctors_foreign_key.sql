-- ============================================
-- FIX DOCTORS TABLE FOREIGN KEY CONSTRAINT
-- ============================================

-- 1. Check current foreign key constraints on doctors table
SELECT
    tc.table_name, 
    tc.constraint_name, 
    tc.constraint_type,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
  AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
WHERE tc.table_name = 'doctors' 
AND tc.constraint_type = 'FOREIGN KEY';

-- 2. Drop the problematic foreign key constraint
ALTER TABLE doctors 
DROP CONSTRAINT IF EXISTS doctors_user_id_fkey;

-- 3. Recreate the foreign key constraint correctly
-- This should reference auth.users(id) with ON DELETE CASCADE
ALTER TABLE doctors
ADD CONSTRAINT doctors_user_id_fkey 
FOREIGN KEY (user_id) 
REFERENCES auth.users(id) 
ON DELETE CASCADE;

-- 4. Check the structure of doctors table
SELECT 
    column_name, 
    data_type, 
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_name = 'doctors'
ORDER BY ordinal_position;

-- 5. Verify the constraint was recreated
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
WHERE tc.table_name = 'doctors' 
AND tc.constraint_type = 'FOREIGN KEY';
