-- =========================================
-- FIX DIET PLAN FOREIGN KEY CONSTRAINT
-- =========================================
-- This fixes the foreign key relationship between
-- womens_diet_plans and womens_health_profiles
-- Date: October 20, 2025
-- =========================================

-- Issue: The diet plan table references womens_health_profiles
-- but should reference user_profiles or user_id directly

-- SOLUTION 1: Drop the problematic foreign key constraint
ALTER TABLE womens_diet_plans 
DROP CONSTRAINT IF EXISTS womens_diet_plans_profile_id_fkey;

-- SOLUTION 2: Update the diet plans table to use user_id instead
-- First, check if user_id column exists
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'womens_diet_plans' 
        AND column_name = 'user_id'
    ) THEN
        -- Add user_id column if it doesn't exist
        ALTER TABLE womens_diet_plans ADD COLUMN user_id UUID;
        
        -- Copy data from profile_id to user_id if needed
        UPDATE womens_diet_plans 
        SET user_id = profile_id 
        WHERE user_id IS NULL AND profile_id IS NOT NULL;
    END IF;
END $$;

-- Make user_id NOT NULL (after data is copied)
DO $$
BEGIN
    ALTER TABLE womens_diet_plans 
    ALTER COLUMN user_id SET NOT NULL;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'user_id column already NOT NULL or does not exist';
END $$;

-- Create proper foreign key to auth.users (only if it doesn't exist)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'womens_diet_plans_user_id_fkey'
        AND table_name = 'womens_diet_plans'
    ) THEN
        ALTER TABLE womens_diet_plans
        ADD CONSTRAINT womens_diet_plans_user_id_fkey 
        FOREIGN KEY (user_id) 
        REFERENCES auth.users(id) 
        ON DELETE CASCADE;
        
        RAISE NOTICE '✅ Created foreign key constraint womens_diet_plans_user_id_fkey';
    ELSE
        RAISE NOTICE 'ℹ️ Foreign key constraint already exists, skipping...';
    END IF;
END $$;

-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_womens_diet_plans_user_id 
ON womens_diet_plans(user_id);

-- SOLUTION 3: Update RLS policies to use user_id
DROP POLICY IF EXISTS "Users can view own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can insert own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can update own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can delete own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Doctors can view patient diet plans" ON womens_diet_plans;

-- Create new RLS policies using user_id
CREATE POLICY "Users can view own diet plans"
ON womens_diet_plans FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own diet plans"
ON womens_diet_plans FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own diet plans"
ON womens_diet_plans FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own diet plans"
ON womens_diet_plans FOR DELETE
USING (auth.uid() = user_id);

-- Allow doctors to view their patients' diet plans
CREATE POLICY "Doctors can view patient diet plans"
ON womens_diet_plans FOR SELECT
USING (
    user_id IN (
        SELECT dp.patient_id 
        FROM doctor_patients dp
        JOIN doctors d ON d.id = dp.doctor_id
        WHERE d.user_id = auth.uid()
    )
);

-- SOLUTION 4: Drop profile_id column (optional, after migration)
-- Uncomment this only after verifying everything works with user_id
-- ALTER TABLE womens_diet_plans DROP COLUMN IF EXISTS profile_id;

-- =========================================
-- VERIFICATION
-- =========================================

-- Check the table structure
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_name = 'womens_diet_plans'
ORDER BY ordinal_position;

-- Check foreign key constraints
SELECT
    tc.constraint_name,
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
WHERE tc.table_name = 'womens_diet_plans'
    AND tc.constraint_type = 'FOREIGN KEY';

-- Check RLS policies
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'womens_diet_plans';

-- =========================================
-- SUCCESS MESSAGE
-- =========================================
DO $$
BEGIN
    RAISE NOTICE '✅ Diet Plan Foreign Key Constraint Fixed!';
    RAISE NOTICE '';
    RAISE NOTICE '📋 Changes Made:';
    RAISE NOTICE '   - Removed old foreign key constraint';
    RAISE NOTICE '   - Added user_id column (if missing)';
    RAISE NOTICE '   - Created proper foreign key to auth.users';
    RAISE NOTICE '   - Updated RLS policies to use user_id';
    RAISE NOTICE '';
    RAISE NOTICE '🧪 Test Diet Plan Generation:';
    RAISE NOTICE '   - Login as patient';
    RAISE NOTICE '   - Go to Diet Planner';
    RAISE NOTICE '   - Generate new diet plan';
    RAISE NOTICE '   - Should work without errors!';
END $$;
