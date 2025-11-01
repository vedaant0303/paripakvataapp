-- Create a trigger to automatically confirm email addresses on signup
-- This bypasses the email confirmation requirement

-- 1. Create function to auto-confirm emails
CREATE OR REPLACE FUNCTION auto_confirm_email()
RETURNS TRIGGER AS $$
BEGIN
  -- Automatically set email_confirmed_at when a new user is created
  IF NEW.email_confirmed_at IS NULL THEN
    NEW.email_confirmed_at := NOW();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Drop trigger if it exists
DROP TRIGGER IF EXISTS on_auth_user_created_confirm_email ON auth.users;

-- 3. Create trigger on auth.users INSERT
CREATE TRIGGER on_auth_user_created_confirm_email
  BEFORE INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION auto_confirm_email();

-- 4. Test by checking the trigger exists
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement
FROM information_schema.triggers
WHERE trigger_name = 'on_auth_user_created_confirm_email';
