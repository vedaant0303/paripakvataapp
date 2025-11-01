-- Check and fix INSERT policy for user_profiles
-- This allows patients to create their own profiles during signup

-- First, check existing INSERT policies
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    cmd
FROM pg_policies
WHERE tablename = 'user_profiles'
AND cmd = 'INSERT';

-- Drop existing INSERT policies that might conflict
DROP POLICY IF EXISTS "Users can insert own profile" ON user_profiles;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON user_profiles;
DROP POLICY IF EXISTS "Allow users to create their own profile" ON user_profiles;

-- Create new INSERT policy
CREATE POLICY "Users can insert own profile"
ON user_profiles FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Verify the policy was created
SELECT 
    policyname,
    permissive,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'user_profiles'
ORDER BY cmd, policyname;
