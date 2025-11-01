# Profile Picture Feature - Setup Guide

## ✅ Changes Made

### 1. **Database Changes**
Run the SQL file `add_profile_picture_column.sql` in Supabase SQL Editor to add the profile_picture_url column.

### 2. **Supabase Storage Setup**

#### Step 1: Create Storage Bucket
1. Go to Supabase Dashboard → Storage
2. Click "Create a new bucket"
3. Bucket name: `avatars`
4. Make it **Public** (check the box)
5. Click "Create bucket"

#### Step 2: Set Storage Policies
Go to Storage → avatars bucket → Policies, and create these policies:

**Policy 1: Allow authenticated users to upload**
```sql
CREATE POLICY "Allow authenticated uploads"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'avatars');
```

**Policy 2: Allow public read access**
```sql
CREATE POLICY "Allow public reads"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');
```

**Policy 3: Allow users to update their own files**
```sql
CREATE POLICY "Allow users to update own files"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

**Policy 4: Allow users to delete their own files**
```sql
CREATE POLICY "Allow users to delete own files"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

### 3. **New Features Added**

#### Profile Screen (`lib/screens/profile_screen.dart`)
- ✅ View all user profile details
- ✅ Upload/change profile picture
- ✅ Edit profile information
- ✅ View Patient ID
- ✅ Read-only email field

#### Custom App Bar (`lib/widgets/custom_app_bar.dart`)
- ✅ Replaced logo with user profile picture
- ✅ Circular profile picture with teal border
- ✅ Click profile picture to open profile page
- ✅ Shows default person icon if no picture uploaded
- ✅ Auto-loads user's picture from database

### 4. **How It Works**

#### User Flow:
1. **Login/Signup** → User creates account
2. **Home Screen** → Profile picture appears in top-left (default icon initially)
3. **Click Profile Picture** → Opens Profile Screen
4. **Click Camera Icon** → Opens gallery to select image
5. **Image Upload** → Automatically uploads to Supabase Storage
6. **Profile Updates** → Picture appears everywhere in app instantly

### 5. **Profile Picture Upload Process**

```dart
// User selects image from gallery
ImagePicker.pickImage()
  ↓
// Image resized to 512x512
maxWidth: 512, maxHeight: 512
  ↓
// Upload to Supabase Storage
bucket: 'avatars'
path: 'profile_pictures/{user_id}_{timestamp}.jpg'
  ↓
// Get public URL
getPublicUrl()
  ↓
// Save URL to database
user_profiles.profile_picture_url
  ↓
// Picture appears in app immediately
```

### 6. **Image Specifications**
- **Max Size**: 512x512 pixels
- **Quality**: 75%
- **Location**: Supabase Storage bucket 'avatars'
- **Path**: `profile_pictures/{user_id}_{timestamp}.{ext}`
- **Public Access**: Yes (anyone can view, only owner can edit)

### 7. **Testing Instructions**

1. **Run the SQL** to add profile_picture_url column
2. **Set up Supabase Storage** as described above
3. **Hot reload the app**
4. **Click profile picture** in top-left corner
5. **Click camera icon** on profile picture
6. **Select an image** from gallery
7. **Wait for upload** (shows progress indicator)
8. **See updated picture** in app bar

### 8. **Profile Page Features**

**View Mode:**
- Display all user information
- Shows profile picture
- Shows Patient ID badge
- "Edit Profile" button

**Edit Mode:**
- All fields become editable (except email)
- Can update: Name, Age, Height, Weight, Disease, Allergies, Pregnancy info
- "Save Changes" and "Cancel" buttons
- Form validation

**Profile Picture:**
- Always editable (click camera icon anytime)
- Instant upload and update
- Shows loading indicator while uploading
- Success/error messages

### 9. **Error Handling**

- ✅ Image upload fails → Shows error message, keeps old picture
- ✅ Network error loading picture → Shows default icon
- ✅ Invalid image → Shows error message
- ✅ Profile update fails → Shows error, doesn't save changes

### 10. **Files Modified/Created**

**Created:**
- `lib/screens/profile_screen.dart` - Complete profile management
- `add_profile_picture_column.sql` - Database schema update

**Modified:**
- `lib/widgets/custom_app_bar.dart` - Profile picture integration

**Unchanged:**
- `pubspec.yaml` - image_picker already added

### 11. **Database Schema**

```sql
user_profiles:
  - profile_picture_url TEXT (NEW)
  - user_id UUID
  - email TEXT
  - full_name TEXT
  - age INTEGER
  - height DOUBLE PRECISION
  - weight DOUBLE PRECISION
  - current_disease TEXT
  - allergies TEXT
  - is_pregnant BOOLEAN
  - pregnancy_months INTEGER
  - patient_unique_id TEXT
  - created_at TIMESTAMP
```

### 12. **Next Steps**

1. ✅ Run `add_profile_picture_column.sql` in Supabase
2. ✅ Create 'avatars' bucket in Supabase Storage
3. ✅ Add the 4 storage policies
4. ✅ Hot reload the app
5. ✅ Test profile picture upload
6. ✅ Test profile editing

## 🎉 Feature Complete!

Users can now:
- Upload profile pictures during or after signup
- View their profile with all details
- Edit their profile information
- See their profile picture everywhere in the app
- Access profile by clicking picture in app bar
