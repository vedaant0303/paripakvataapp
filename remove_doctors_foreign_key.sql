-- ============================================
-- SIMPLE FIX: Remove Foreign Key Constraint
-- ============================================
-- This removes the foreign key constraint that's causing the signup issue

-- 1. Check what foreign keys exist
SELECT 
    conname AS constraint_name,
    conrelid::regclass AS table_name,
    confrelid::regclass AS referenced_table
FROM pg_constraint
WHERE conrelid = 'doctors'::regclass
AND contype = 'f';

-- 2. Drop ALL foreign key constraints on doctors table
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (
        SELECT conname 
        FROM pg_constraint 
        WHERE conrelid = 'doctors'::regclass 
        AND contype = 'f'
    ) LOOP
        EXECUTE 'ALTER TABLE doctors DROP CONSTRAINT IF EXISTS ' || quote_ident(r.conname);
        RAISE NOTICE 'Dropped constraint: %', r.conname;
    END LOOP;
END $$;

-- 3. Verify constraints were dropped
SELECT 
    conname AS constraint_name,
    conrelid::regclass AS table_name
FROM pg_constraint
WHERE conrelid = 'doctors'::regclass
AND contype = 'f';

-- 4. Check if any data exists in doctors table
SELECT COUNT(*) as total_doctors FROM doctors;

-- 5. Show sample doctor records (if any)
SELECT id, user_id, name, email FROM doctors LIMIT 5;
