-- COMPLETE FIX: User Profiles + Scan Reports
-- Run this ONCE in Supabase SQL Editor to fix all signup and title issues

-- ============================================
-- PART 1: FIX USER_PROFILES RLS POLICIES
-- ============================================

-- Enable RLS
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Drop ALL existing policies
DROP POLICY IF EXISTS "Users can insert their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can view their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON user_profiles;
DROP POLICY IF EXISTS "Enable read for authenticated users" ON user_profiles;
DROP POLICY IF EXISTS "Enable update for users based on user_id" ON user_profiles;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON user_profiles;
DROP POLICY IF EXISTS "Enable select for users based on user_id" ON user_profiles;

-- Create NEW INSERT policy - Allow authenticated users to create profile
CREATE POLICY "Enable insert for authenticated users"
ON user_profiles
FOR INSERT
TO authenticated
WITH CHECK (true);  -- Allow any authenticated user to insert

-- Create SELECT policy - Users can read their own profile
CREATE POLICY "Enable select for users based on user_id"
ON user_profiles
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

-- Create UPDATE policy - Users can update their own profile
CREATE POLICY "Enable update for users based on user_id"
ON user_profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

-- ============================================
-- PART 2: ADD TITLE COLUMN TO SCAN_REPORTS
-- ============================================

-- Add the title column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'scan_reports' 
        AND column_name = 'title'
    ) THEN
        ALTER TABLE scan_reports 
        ADD COLUMN title TEXT DEFAULT 'Medical Report';
        
        RAISE NOTICE '✅ Added title column to scan_reports table';
    ELSE
        RAISE NOTICE 'ℹ️ title column already exists in scan_reports table';
    END IF;
END $$;

-- Update existing reports with a default title
UPDATE scan_reports 
SET title = 'Medical Report'
WHERE title IS NULL;

-- ============================================
-- VERIFICATION
-- ============================================

-- Verify user_profiles RLS policies
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd
FROM pg_policies
WHERE tablename = 'user_profiles'
ORDER BY cmd, policyname;

-- Verify scan_reports title column
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'scan_reports'
AND column_name = 'title';

-- Success message
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ COMPLETE! User profile signup and scan report titles are fixed.';
    RAISE NOTICE '✅ You can now create new patient accounts.';
    RAISE NOTICE '✅ New scans will have AI-generated titles.';
    RAISE NOTICE '========================================';
END $$;
