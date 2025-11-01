-- Complete fix for user_profiles table - adds ALL missing columns
-- This fixes all PostgrestException errors during patient signup

-- 1. Add user_id column (UUID, primary key)
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'user_id'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN user_id UUID PRIMARY KEY DEFAULT gen_random_uuid();
        RAISE NOTICE '✅ Added user_id column';
    ELSE
        RAISE NOTICE 'ℹ️ user_id column already exists';
    END IF;
END $$;

-- 2. Add email column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'email'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN email TEXT NULL;
        RAISE NOTICE '✅ Added email column';
    ELSE
        RAISE NOTICE 'ℹ️ email column already exists';
    END IF;
END $$;

-- 3. Add full_name column (your app uses 'name' but table might use 'full_name')
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'full_name'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN full_name TEXT NULL;
        RAISE NOTICE '✅ Added full_name column';
    ELSE
        RAISE NOTICE 'ℹ️ full_name column already exists';
    END IF;
END $$;

-- 4. Add age column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'age'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN age INTEGER NULL;
        RAISE NOTICE '✅ Added age column';
    ELSE
        RAISE NOTICE 'ℹ️ age column already exists';
    END IF;
END $$;

-- 5. Add height column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'height'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN height DOUBLE PRECISION NULL;
        RAISE NOTICE '✅ Added height column';
    ELSE
        RAISE NOTICE 'ℹ️ height column already exists';
    END IF;
END $$;

-- 6. Add weight column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'weight'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN weight DOUBLE PRECISION NULL;
        RAISE NOTICE '✅ Added weight column';
    ELSE
        RAISE NOTICE 'ℹ️ weight column already exists';
    END IF;
END $$;

-- 7. Add current_disease column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'current_disease'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN current_disease TEXT NULL;
        RAISE NOTICE '✅ Added current_disease column';
    ELSE
        RAISE NOTICE 'ℹ️ current_disease column already exists';
    END IF;
END $$;

-- 8. Add allergies column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'allergies'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN allergies TEXT NULL;
        RAISE NOTICE '✅ Added allergies column';
    ELSE
        RAISE NOTICE 'ℹ️ allergies column already exists';
    END IF;
END $$;

-- 9. Add is_pregnant column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'is_pregnant'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN is_pregnant BOOLEAN DEFAULT FALSE;
        RAISE NOTICE '✅ Added is_pregnant column';
    ELSE
        RAISE NOTICE 'ℹ️ is_pregnant column already exists';
    END IF;
END $$;

-- 10. Add pregnancy_months column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'pregnancy_months'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN pregnancy_months INTEGER NULL;
        RAISE NOTICE '✅ Added pregnancy_months column';
    ELSE
        RAISE NOTICE 'ℹ️ pregnancy_months column already exists';
    END IF;
END $$;

-- 11. Add patient_unique_id column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'patient_unique_id'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN patient_unique_id TEXT NULL;
        RAISE NOTICE '✅ Added patient_unique_id column';
    ELSE
        RAISE NOTICE 'ℹ️ patient_unique_id column already exists';
    END IF;
END $$;

-- 12. Add created_at column
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'user_profiles' AND column_name = 'created_at'
    ) THEN
        ALTER TABLE user_profiles ADD COLUMN created_at TIMESTAMPTZ DEFAULT NOW();
        RAISE NOTICE '✅ Added created_at column';
    ELSE
        RAISE NOTICE 'ℹ️ created_at column already exists';
    END IF;
END $$;

-- Verify all columns exist
SELECT 
    column_name, 
    data_type, 
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_name = 'user_profiles'
ORDER BY ordinal_position;

-- Show summary
SELECT 
    'Total columns in user_profiles: ' || COUNT(*)::TEXT as summary
FROM information_schema.columns
WHERE table_name = 'user_profiles';
