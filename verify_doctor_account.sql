-- Check if Dr.sahil@gmail.com exists in auth.users
SELECT 
    'auth.users' as table_name,
    id,
    email,
    created_at,
    email_confirmed_at,
    confirmation_sent_at
FROM auth.users
WHERE email = 'Dr.sahil@gmail.com'
UNION ALL
SELECT 
    'auth.users (lowercase)' as table_name,
    id,
    email,
    created_at,
    email_confirmed_at,
    confirmation_sent_at
FROM auth.users
WHERE email = 'dr.sahil@gmail.com';

-- Check if Dr.sahil@gmail.com exists in doctors table
SELECT 
    'doctors table' as source,
    id::text,
    user_id::text,
    email,
    name,
    created_at::text,
    null::timestamp
FROM doctors
WHERE email = 'Dr.sahil@gmail.com' OR email = 'dr.sahil@gmail.com';

-- Check ALL recent auth.users (last 10)
SELECT 
    id,
    email,
    created_at,
    email_confirmed_at
FROM auth.users
ORDER BY created_at DESC
LIMIT 10;
