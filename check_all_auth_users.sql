-- Check ALL users in auth.users
SELECT 
    id,
    email,
    created_at,
    email_confirmed_at,
    confirmed_at,
    last_sign_in_at
FROM auth.users
ORDER BY created_at DESC
LIMIT 20;

-- Check ALL doctors
SELECT 
    id,
    user_id,
    name,
    email,
    specialty,
    created_at
FROM doctors
ORDER BY created_at DESC;

-- Check for specific email in auth.users
SELECT 
    id,
    email,
    created_at,
    email_confirmed_at
FROM auth.users
WHERE email = 'vedaantambolkar@gmail.com';

-- Check for specific email in doctors table
SELECT * FROM doctors WHERE email = 'vedaantambolkar@gmail.com';
