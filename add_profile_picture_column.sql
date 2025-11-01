-- Add profile_picture_url column to user_profiles table
-- Run this in Supabase SQL Editor

ALTER TABLE user_profiles
ADD COLUMN IF NOT EXISTS profile_picture_url TEXT;

-- Add comment
COMMENT ON COLUMN user_profiles.profile_picture_url IS 'URL of user profile picture from Supabase Storage';

-- Verify
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'user_profiles' 
AND column_name = 'profile_picture_url';
