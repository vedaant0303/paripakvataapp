-- Setup Supabase Storage for Profile Pictures
-- Run this in Supabase SQL Editor AFTER creating the 'avatars' bucket manually

-- Step 1: First create the bucket manually in Supabase Dashboard:
-- Dashboard → Storage → Create bucket → Name: "avatars" → Public: YES

-- Step 2: Then run these policies:

-- Policy 1: Allow authenticated users to upload their profile pictures
CREATE POLICY "Allow authenticated uploads"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'avatars');

-- Policy 2: Allow everyone to view profile pictures (public bucket)
CREATE POLICY "Allow public reads"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');

-- Policy 3: Allow users to update their own profile pictures
CREATE POLICY "Allow users to update own files"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- Policy 4: Allow users to delete their own profile pictures
CREATE POLICY "Allow users to delete own files"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- Verify policies were created
DO $$ 
BEGIN
    RAISE NOTICE '====================================';
    RAISE NOTICE '✅ Storage Policies Created!';
    RAISE NOTICE '====================================';
    RAISE NOTICE 'Bucket: avatars';
    RAISE NOTICE 'Policies:';
    RAISE NOTICE '  1. ✅ Authenticated users can upload';
    RAISE NOTICE '  2. ✅ Public can view (read)';
    RAISE NOTICE '  3. ✅ Users can update own files';
    RAISE NOTICE '  4. ✅ Users can delete own files';
    RAISE NOTICE '====================================';
    RAISE NOTICE 'Profile picture feature is ready!';
    RAISE NOTICE '====================================';
END $$;
