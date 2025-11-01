# 🔧 Fix Diet Plan Database Error

## ❌ The Error You're Seeing

```
PostgresException(message: update or delete on table "womens_health_profiles" violates foreign key constraint "womens_diet_plans_profile_id_fkey" on table "womens_diet_plans", code: 23503)
```

## 🎯 What This Means

The diet plan table is pointing to the wrong table (`womens_health_profiles` instead of `auth.users`). This causes a conflict when generating diet plans.

## ✅ Quick Fix (5 Minutes)

### Step 1: Go to Supabase
1. Open your browser
2. Go to [supabase.com](https://supabase.com)
3. Login to your account
4. Select your **Paripakvata** project

### Step 2: Run the SQL Fix
1. Click **SQL Editor** in the left sidebar (looks like `</>`)
2. Click **+ New query**
3. Open `fix_diet_plan_foreign_key.sql` from your project folder
4. **Copy ALL the SQL** from that file
5. **Paste** it in the Supabase SQL Editor
6. Click **RUN** (bottom right, or press F5)

### Step 3: Verify Success
You should see green checkmarks and messages like:
```
✅ Diet Plan Foreign Key Constraint Fixed!

📋 Changes Made:
   - Removed old foreign key constraint
   - Added user_id column (if missing)
   - Created proper foreign key to auth.users
   - Updated RLS policies to use user_id
```

### Step 4: Test in Your App
1. Close and restart your app
2. Login as a **patient**
3. Go to **Diet Planner**
4. Select your health profile
5. Click **Generate Diet Plan**
6. ✅ Should work perfectly now!

## 🔍 What We Fixed

| Before | After |
|--------|-------|
| `womens_diet_plans` → `womens_health_profiles` (❌ wrong) | `womens_diet_plans` → `auth.users` (✅ correct) |
| Used `profile_id` column | Uses `user_id` column |
| Foreign key constraint errors | Works smoothly |

## 🧪 Testing Checklist

After running the SQL, test these features:

- [ ] Generate new diet plan (should work)
- [ ] View existing diet plans (should show)
- [ ] Update health profile (should work)
- [ ] Delete old diet plans (should work)
- [ ] Doctor viewing patient diet (should work)

## 🆘 Still Not Working?

If you still see errors after running the SQL:

1. **Check if SQL ran successfully**
   - Look for green checkmarks in Supabase
   - No red error messages

2. **Restart your app completely**
   - Stop the app (`flutter run` terminal)
   - Press Ctrl+C to stop
   - Run `flutter run` again

3. **Clear app data (if needed)**
   - Uninstall the app from your phone
   - Reinstall it
   - Login again

4. **Check Supabase logs**
   - Go to Supabase → Logs
   - Look for any errors related to `womens_diet_plans`

## 📝 Technical Details

The issue was a circular dependency:
```
womens_health_profiles ← womens_diet_plans
```

We simplified it to:
```
auth.users ← womens_diet_plans
```

This is cleaner and avoids foreign key conflicts when managing health profiles.

---

**Need Help?** Share a screenshot of any error messages you see after running the SQL!
