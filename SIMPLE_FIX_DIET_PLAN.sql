-- =========================================
-- SIMPLE FIX FOR DIET PLAN ERROR
-- =========================================
-- Just copy and paste this entire file into Supabase SQL Editor
-- =========================================

-- Step 1: Drop the problematic old constraint
ALTER TABLE womens_diet_plans 
DROP CONSTRAINT IF EXISTS womens_diet_plans_profile_id_fkey;

-- Step 2: Make sure user_id column exists and has data
DO $$
BEGIN
    -- Check if user_id column exists
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'womens_diet_plans' 
        AND column_name = 'user_id'
    ) THEN
        -- Add user_id column
        ALTER TABLE womens_diet_plans ADD COLUMN user_id UUID;
        
        -- Copy data from profile_id to user_id
        UPDATE womens_diet_plans 
        SET user_id = profile_id 
        WHERE user_id IS NULL AND profile_id IS NOT NULL;
        
        -- Make it NOT NULL
        ALTER TABLE womens_diet_plans ALTER COLUMN user_id SET NOT NULL;
        
        RAISE NOTICE '✅ Created user_id column and copied data';
    ELSE
        RAISE NOTICE 'ℹ️ user_id column already exists';
    END IF;
END $$;

-- Step 3: Update RLS policies to prevent errors
DROP POLICY IF EXISTS "Users can view own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can insert own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can update own diet plans" ON womens_diet_plans;
DROP POLICY IF EXISTS "Users can delete own diet plans" ON womens_diet_plans;

-- Create new RLS policies using user_id (safe method)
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

-- Success message
DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '✅✅✅ DIET PLAN FIXED! ✅✅✅';
    RAISE NOTICE '';
    RAISE NOTICE 'You can now:';
    RAISE NOTICE '  1. Close your app';
    RAISE NOTICE '  2. Restart flutter run';
    RAISE NOTICE '  3. Generate diet plans successfully!';
    RAISE NOTICE '';
END $$;
