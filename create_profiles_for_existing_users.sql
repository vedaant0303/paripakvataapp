-- ============================================
-- CREATE PROFILES FOR EXISTING AUTH USERS
-- ============================================
-- This will create user_profiles for users who only exist in auth.users

-- 1. Insert profiles for users who don't have one
INSERT INTO user_profiles (
    user_id,
    email,
    full_name,
    patient_unique_id,
    created_at
)
SELECT 
    au.id,
    au.email,
    COALESCE(au.raw_user_meta_data->>'full_name', 
             au.raw_user_meta_data->>'name',
             split_part(au.email, '@', 1)) as full_name,
    'PT' || upper(substr(md5(random()::text || au.id::text), 1, 8)) as patient_unique_id,
    au.created_at
FROM auth.users au
WHERE NOT EXISTS (
    SELECT 1 FROM user_profiles up 
    WHERE up.user_id = au.id
);

-- 2. Verify the insert
SELECT 
    COUNT(*) as total_profiles_created
FROM user_profiles;

-- 3. Show the newly created profiles
SELECT 
    user_id,
    email,
    full_name,
    patient_unique_id,
    created_at
FROM user_profiles
ORDER BY created_at DESC;

-- 4. Verify all auth users now have profiles
SELECT 
    (SELECT COUNT(*) FROM auth.users) as total_auth_users,
    (SELECT COUNT(*) FROM user_profiles) as total_profiles,
    (SELECT COUNT(*) FROM auth.users) - (SELECT COUNT(*) FROM user_profiles) as missing_profiles;
