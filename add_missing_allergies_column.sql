-- Add missing columns to user_profiles table
-- This fixes the PostgrestException errors during patient signup

-- Add the current_disease column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'user_profiles' 
        AND column_name = 'current_disease'
    ) THEN
        ALTER TABLE user_profiles 
        ADD COLUMN current_disease TEXT NULL;
        
        RAISE NOTICE '✅ Added current_disease column to user_profiles table';
    ELSE
        RAISE NOTICE 'ℹ️ current_disease column already exists in user_profiles table';
    END IF;
END $$;

-- Add the allergies column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'user_profiles' 
        AND column_name = 'allergies'
    ) THEN
        ALTER TABLE user_profiles 
        ADD COLUMN allergies TEXT NULL;
        
        RAISE NOTICE '✅ Added allergies column to user_profiles table';
    ELSE
        RAISE NOTICE 'ℹ️ allergies column already exists in user_profiles table';
    END IF;
END $$;

-- Verify both columns were added
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'user_profiles'
AND column_name IN ('current_disease', 'allergies')
ORDER BY column_name;

-- Show current table structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'user_profiles'
ORDER BY ordinal_position;
