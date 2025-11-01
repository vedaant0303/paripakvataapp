# 🔒 RLS POLICY FIX - USER PROFILES

## ❌ CURRENT ERROR
```
Error: PostgrestException(message: new row violates row-level security 
policy for table "user_profiles", code: 42501, details: Unauthorized, hint: null)
```

## 🔍 WHAT THIS MEANS
- ✅ All columns now exist in the database
- ✅ Your app code is correct
- ❌ **Row-Level Security (RLS) is blocking the INSERT**

**Row-Level Security** is a PostgreSQL feature that restricts which rows users can insert/read/update. Your current RLS policy is **too restrictive** and won't let new users create their profile!

## ✅ COMPLETE FIX (3 SQL Files in Order)

### Step 1: Fix Table Columns
**File**: `fix_user_profiles_columns_complete.sql`  
**Status**: ✅ Should be done already

Run this in Supabase SQL Editor if you haven't:
- Adds all missing columns (current_disease, allergies, etc.)

### Step 2: Fix RLS Policies (NEW!)
**File**: `fix_user_profiles_rls_policies.sql`  
**Status**: ⚠️ **RUN THIS NOW!**

1. Open Supabase Dashboard → SQL Editor
2. Copy and paste entire `fix_user_profiles_rls_policies.sql`
3. Click **Run**

This will:
- ✅ Remove old restrictive policies
- ✅ Create new policy: "Users can insert their own profile"
- ✅ Create read policy: "Users can view their own profile"
- ✅ Create update policy: "Users can update their own profile"

### Step 3: Re-run Patient ID Trigger
**File**: `fix_patient_id_system_complete.sql`  
**Status**: ✅ Already done (you have 5 patients with IDs)

## 🧪 TEST SIGNUP AFTER FIXING RLS

### Restart App (if needed):
```bash
flutter run
```

### Create Test Account:
1. Full Name: **dinesh**
2. Email: **dinesh1302@gmail.com**
3. Password: ••••••
4. Age: **22**
5. Height: **156**
6. Weight: **56**
7. Current Disease: (leave empty)
8. Allergies: (leave empty)
9. Are you pregnant: ☐ (unchecked)

Click **Sign Up**

## 🎯 EXPECTED RESULT
✅ Account created successfully!
✅ Patient ID generated automatically
✅ Welcome email sent
✅ No more "Unauthorized" error!

## 📋 WHAT THE RLS FIX DOES

### Old Policy (Broken):
- 🚫 Too restrictive - blocks new user signups
- 🚫 Might be checking wrong columns
- 🚫 Prevents INSERT operations

### New Policy (Working):
```sql
CREATE POLICY "Users can insert their own profile"
ON user_profiles
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);
```

This allows:
- ✅ Authenticated users to INSERT their own profile
- ✅ Checks that `auth.uid()` matches `user_id` (security maintained)
- ✅ Blocks users from creating profiles for other users

## 🔐 SECURITY MAINTAINED
The new policies are **still secure**:
- ✅ Users can only create/read/update **their own** profile
- ✅ No user can access another user's data
- ✅ Requires authentication (can't be used by anonymous users)
- ✅ Uses `auth.uid()` to verify identity

## 🐛 WHY THIS ERROR HAPPENED

**Timeline of Issues:**
1. ❌ Missing `allergies` column → Fixed
2. ❌ Missing `current_disease` column → Fixed
3. ❌ Wrong column names (`id` vs `user_id`) → Fixed in code
4. ❌ **RLS policy too restrictive** → Need to fix now!

## 🚀 FINAL CHECKLIST

Before testing signup:
- [ ] Run `fix_user_profiles_columns_complete.sql` in Supabase
- [ ] Run `fix_user_profiles_rls_policies.sql` in Supabase (NEW!)
- [ ] Restart Flutter app
- [ ] Try creating account with dinesh1302@gmail.com
- [ ] Check for success message with Patient ID
- [ ] Check email inbox for welcome email

## 💡 UNDERSTANDING RLS

**RLS = Row-Level Security**
- Database feature that controls access to rows
- Each table can have multiple policies
- Policies define who can INSERT/SELECT/UPDATE/DELETE
- Your policy was blocking new user signups

**Common RLS Patterns:**
```sql
-- Allow users to see only their own data
USING (auth.uid() = user_id)

-- Allow users to insert only their own data  
WITH CHECK (auth.uid() = user_id)
```

---
**Created**: October 20, 2025  
**Issue**: RLS policy blocking user profile creation  
**Status**: SQL fix ready - run fix_user_profiles_rls_policies.sql
