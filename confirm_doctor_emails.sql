-- Manually confirm all doctor email addresses in auth.users
-- Note: confirmed_at is auto-generated, we only update email_confirmed_at
UPDATE auth.users
SET email_confirmed_at = NOW()
WHERE email IN (
    'dr.sahil@gmail.com',
    '10.vedaantambolkaryhs@gmail.com',
    'brandnew@gmail.com',
    'testpatient999@gmail.com',
    'veduambolkar@gmail.com',
    'vedaant.233926101@vcet.edu.in'
);

-- Verify the update
SELECT 
    id,
    email,
    created_at,
    email_confirmed_at,
    confirmed_at
FROM auth.users
WHERE email IN (
    'dr.sahil@gmail.com',
    '10.vedaantambolkaryhs@gmail.com',
    'brandnew@gmail.com',
    'testpatient999@gmail.com',
    'veduambolkar@gmail.com',
    'vedaant.233926101@vcet.edu.in'
)
ORDER BY created_at DESC;
