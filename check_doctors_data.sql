-- Check all doctors in the database
SELECT 
    id,
    user_id,
    name,
    email,
    specialty,
    created_at
FROM doctors
ORDER BY created_at DESC;

-- Check if the email exists in auth.users
SELECT 
    id,
    email,
    created_at,
    email_confirmed_at,
    last_sign_in_at
FROM auth.users
WHERE email LIKE '%tejas%' OR email LIKE '%vedaant%'
ORDER BY created_at DESC;

-- Check for any doctor with this specific email
SELECT * FROM doctors WHERE email = '10a.vedaantambolkaryhs@gmail.com';
SELECT * FROM doctors WHERE email = 'tejas.233996102@vcet.edu.in';
SELECT * FROM doctors WHERE email = 'vedaant.233926101@vcet.edu.in';
