-- COMPLETE FIX FOR USER_PROFILES TABLE
-- Run this entire SQL in Supabase SQL Editor to fix all issues at once

-- ============================================
-- PART 1: ADD ALL MISSING COLUMNS
-- ============================================

-- Add user_id column (primary key)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'user_id'
    ) THEN
        -- Check if 'id' column exists and rename it
        IF EXISTS (
            SELECT 1 FROM information_schema.columns 
            WHERE table_name = 'user_profiles' AND column_name = 'id'
        ) THEN
            ALTER TABLE user_profiles RENAME COLUMN id TO user_id;
            RAISE NOTICE '✅ Renamed id column to user_id';
        ELSE
            ALTER TABLE user_profiles ADD COLUMN user_id UUID PRIMARY KEY DEFAULT gen_random_uuid();
            RAISE NOTICE '✅ Added user_id column';
        END IF;
    ELSE
        RAISE NOTICE 'ℹ️ user_id column already exists';
    END IF;
END $$;

-- Add email column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'email'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN email TEXT NULL;
        RAISE NOTICE '✅ Added email column';
    END IF;
END $$;

-- Add full_name column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'full_name'
    ) THEN
        -- Check if 'name' column exists and rename it
        IF EXISTS (
            SELECT 1 FROM information_schema.columns 
            WHERE table_name = 'user_profiles' AND column_name = 'name'
        ) THEN
            ALTER TABLE user_profiles RENAME COLUMN name TO full_name;
            RAISE NOTICE '✅ Renamed name column to full_name';
        ELSE
            ALTER TABLE user_profiles ADD COLUMN full_name TEXT NULL;
            RAISE NOTICE '✅ Added full_name column';
        END IF;
    ELSE
        RAISE NOTICE 'ℹ️ full_name column already exists';
    END IF;
END $$;

-- Add age column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'age'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN age INTEGER NULL;
        RAISE NOTICE '✅ Added age column';
    END IF;
END $$;

-- Add height column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'height'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN height DOUBLE PRECISION NULL;
        RAISE NOTICE '✅ Added height column';
    END IF;
END $$;

-- Add weight column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'weight'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN weight DOUBLE PRECISION NULL;
        RAISE NOTICE '✅ Added weight column';
    END IF;
END $$;

-- Add current_disease column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'current_disease'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN current_disease TEXT NULL;
        RAISE NOTICE '✅ Added current_disease column';
    END IF;
END $$;

-- Add allergies column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'allergies'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN allergies TEXT NULL;
        RAISE NOTICE '✅ Added allergies column';
    END IF;
END $$;

-- Add is_pregnant column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'is_pregnant'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN is_pregnant BOOLEAN DEFAULT FALSE;
        RAISE NOTICE '✅ Added is_pregnant column';
    END IF;
END $$;

-- Add pregnancy_months column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'pregnancy_months'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN pregnancy_months INTEGER NULL;
        RAISE NOTICE '✅ Added pregnancy_months column';
    END IF;
END $$;

-- Add patient_unique_id column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'patient_unique_id'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN patient_unique_id TEXT NULL;
        RAISE NOTICE '✅ Added patient_unique_id column';
    END IF;
END $$;

-- Add created_at column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'created_at'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN created_at TIMESTAMPTZ DEFAULT NOW();
        RAISE NOTICE '✅ Added created_at column';
    END IF;
END $$;

-- ============================================
-- PART 2: FIX ROW-LEVEL SECURITY POLICIES
-- ============================================

-- Enable RLS
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Drop all existing policies
DROP POLICY IF EXISTS "Users can insert their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can view their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON user_profiles;
DROP POLICY IF EXISTS "Enable insert for authenticated users" ON user_profiles;
DROP POLICY IF EXISTS "Enable read for authenticated users" ON user_profiles;
DROP POLICY IF EXISTS "Enable update for users based on user_id" ON user_profiles;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON user_profiles;
DROP POLICY IF EXISTS "Enable select for users based on user_id" ON user_profiles;

-- Create INSERT policy - Allow authenticated users to create their own profile
CREATE POLICY "Users can insert their own profile"
ON user_profiles
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

-- Create SELECT policy - Allow users to read their own profile
CREATE POLICY "Users can view their own profile"
ON user_profiles
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

-- Create UPDATE policy - Allow users to update their own profile
CREATE POLICY "Users can update their own profile"
ON user_profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

-- ============================================
-- PART 3: PATIENT ID GENERATION SYSTEM
-- ============================================

-- Drop existing functions first (to avoid type conflicts)
DROP FUNCTION IF EXISTS generate_patient_unique_id();
DROP FUNCTION IF EXISTS set_patient_unique_id();

-- Create function to generate unique patient ID
CREATE OR REPLACE FUNCTION generate_patient_unique_id()
RETURNS TEXT AS $$
DECLARE
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result TEXT := 'PT';
    i INT;
BEGIN
    FOR i IN 1..8 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Create trigger function to set patient unique ID
CREATE OR REPLACE FUNCTION set_patient_unique_id()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.patient_unique_id IS NULL OR NEW.patient_unique_id = '' THEN
        NEW.patient_unique_id := generate_patient_unique_id();
        
        -- Ensure uniqueness
        WHILE EXISTS (SELECT 1 FROM user_profiles WHERE patient_unique_id = NEW.patient_unique_id) LOOP
            NEW.patient_unique_id := generate_patient_unique_id();
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS trigger_set_patient_unique_id ON user_profiles;

-- Create trigger to auto-generate patient ID
CREATE TRIGGER trigger_set_patient_unique_id
BEFORE INSERT ON user_profiles
FOR EACH ROW
EXECUTE FUNCTION set_patient_unique_id();

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Show all columns
SELECT 
    column_name, 
    data_type, 
    is_nullable
FROM information_schema.columns
WHERE table_name = 'user_profiles'
ORDER BY ordinal_position;

-- Show RLS policies
SELECT 
    policyname,
    cmd,
    permissive
FROM pg_policies
WHERE tablename = 'user_profiles';

-- Show RLS status
SELECT 
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE tablename = 'user_profiles';

-- Final success message
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE '✅ COMPLETE! All columns, RLS policies, and Patient ID trigger are set up.';
    RAISE NOTICE 'You can now test patient signup in your app!';
    RAISE NOTICE '========================================';
END $$;
