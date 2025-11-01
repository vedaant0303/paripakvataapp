-- FIX: Allow new users to insert their profile into user_profiles
-- The problem: Users are created in auth.users but can't insert into user_profiles due to RLS

-- ============================================
-- STEP 1: Ensure user_profiles table has all required columns
-- ============================================

-- Check what columns exist
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'user_profiles'
ORDER BY ordinal_position;

-- ============================================
-- STEP 2: Fix RLS Policies to Allow INSERT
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

-- Create NEW INSERT policy - This allows authenticated users to create their profile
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
-- STEP 3: Verify RLS Policies
-- ============================================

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

-- ============================================
-- SUCCESS MESSAGE
-- ============================================

DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ RLS policies updated!';
    RAISE NOTICE '✅ Authenticated users can now INSERT into user_profiles';
    RAISE NOTICE '✅ Try creating a new patient account in your app';
    RAISE NOTICE '========================================';
END $$;
