# Video Consultation Feature Setup Guide

## 📋 Overview
The Video Consultation feature allows users to browse doctors by specialty, view profiles with reviews, book appointments, and manage their consultation history.

## 🗄️ Database Setup

### Step 1: Run the SQL Script
1. Open your **Supabase Dashboard** at https://uuoepevgxnqiqywcvyzj.supabase.co
2. Navigate to **SQL Editor** in the left sidebar
3. Click "**New Query**"
4. Copy the entire contents from `video_consultation_database.sql`
5. Paste into the SQL editor
6. Click "**Run**" to execute

### What Gets Created:
- **5 Tables:**
  - `doctors` - Doctor profiles with specialties, fees, ratings
  - `doctor_time_slots` - Weekly availability schedules
  - `consultations` - Appointment bookings and history
  - `prescriptions` - Digital prescriptions with medications
  - `doctor_reviews` - Patient reviews and ratings

- **6 Sample Doctors:**
  - Dr. Priya Sharma (Gynecology) - ₹800
  - Dr. Anjali Mehta (Pediatrics) - ₹600
  - Dr. Rajesh Kumar (General Medicine) - ₹500
  - Dr. Sneha Reddy (Dermatology) - ₹700
  - Dr. Kavita Singh (Nutrition) - ₹550
  - Dr. Meera Patel (Mental Health) - ₹900

- **2 Database Triggers:**
  - `update_doctor_rating()` - Auto-calculates average rating when reviews are added
  - `update_doctor_consultation_count()` - Tracks total consultations per doctor

- **RLS Policies:**
  - Patients can only view their own consultations and prescriptions
  - All users can view doctor profiles and reviews
  - Only authenticated users can book consultations and submit reviews

### Step 2: Verify Installation
1. Go to **Table Editor** in Supabase Dashboard
2. Check that all 5 tables appear:
   - ✅ doctors
   - ✅ doctor_time_slots
   - ✅ consultations
   - ✅ prescriptions
   - ✅ doctor_reviews
3. Click on **doctors** table and verify 6 sample doctors are present

## 📱 Features Implemented

### 1. Doctor List Screen (`doctor_list_screen.dart`)
**Features:**
- Browse all available doctors
- Search by name or specialty
- Filter by specialty chips (All, Gynecology, Pediatrics, etc.)
- View doctor cards showing:
  - Profile image
  - Name with verification badge
  - Specialty
  - Rating and review count
  - Years of experience
  - Consultation fee
  - Quick "Book" button

**Navigation:**
- Tap any doctor card → Opens Doctor Profile Screen

### 2. Doctor Profile Screen (`doctor_profile_screen.dart`)
**Features:**
- Hero animation from list screen
- Profile header with circular image
- Statistics cards:
  - Rating (⭐)
  - Total Patients (👥)
  - Years of Experience (💼)
- About section showing:
  - Qualification
  - Languages spoken
  - Hospital affiliation
  - Consultation fee
  - Bio/description
- Reviews section:
  - Star ratings
  - Patient comments
  - Verified badges for actual patients
  - Shows up to 5 recent reviews
- Floating "Book Consultation" button

**Navigation:**
- "Book Consultation" button → Opens Book Consultation Screen

### 3. Book Consultation Screen (`book_consultation_screen.dart`)
**Features:**
- Doctor info summary card
- Consultation type selector:
  - 📹 Video Call
  - 📞 Audio Call
  - 💬 Chat
- Interactive calendar date picker (next 30 days)
- Available time slots grid:
  - Shows doctor's available times
  - Filters out already booked slots
  - Visual selection with pink gradient
  - Time formatted in 12-hour format (AM/PM)
- Optional symptoms text field
- Optional additional notes field
- "Confirm Booking" button
- Success/error notifications

**How it works:**
1. User selects consultation type
2. Picks a date from calendar
3. System loads available time slots for that date
4. User selects a time slot
5. Optionally adds symptoms and notes
6. Confirms booking
7. Consultation saved to database with "scheduled" status
8. Payment status set to "pending" (for Phase 2)

### 4. Consultation History Screen (`consultation_history_screen.dart`)
**Features:**
- Three tabs:
  - **Upcoming** - Scheduled and in-progress consultations
  - **Completed** - Finished consultations
  - **Cancelled** - Cancelled or no-show appointments
- Consultation cards showing:
  - Status badge (color-coded)
  - Consultation type icon
  - Date and time
  - Consultation fee
  - Payment status badge
- Action buttons per tab:
  - **Upcoming:** "Cancel" + "Join Call" buttons
  - **Completed:** "Rate Doctor" button
  - **Cancelled:** No actions
- Pull-to-refresh functionality
- Empty states for each tab

**Join Call Feature (Phase 1):**
- Currently shows a dialog with meeting link placeholder
- Phase 2 will integrate actual video calling (Agora/Jitsi)
- Meeting link format: `https://meet.paripakvata.com/consultation-{id}`

### 5. Review Doctor Screen (`review_doctor_screen.dart`)
**Features:**
- 5-star rating selector with animations
- Rating label (Poor, Fair, Good, Very Good, Excellent)
- Multi-line comment text field (500 char limit)
- Quick tag chips for fast reviews:
  - 👍 Professional
  - 😊 Friendly
  - ⏰ Punctual
  - 💡 Informative
  - 🎯 Accurate Diagnosis
  - ❤️ Caring
  - 👂 Good Listener
- Tap chip to add tag to comment
- "Submit Review" button
- "Skip for now" option
- Review marked as "verified" (because user had consultation)
- Auto-updates doctor's average rating via database trigger

## 🎨 Design System

### Color Palette:
- Primary Pink: `#FF69B4`
- Light Pink: `#FFB6C1`
- Deep Rose: `#D4547C`
- Cream Background: `#FAF3F0`
- Consultation Blue: `#87CEEB` → `#4682B4` (gradient)

### UI Elements:
- Rounded corners: 20px border radius
- Soft shadows: `0, 4px blur with 5% black`
- Gradient buttons and cards
- Emojis for visual appeal
- Hero animations for profile images
- Smooth transitions between screens

## 🔄 User Flow

### Complete Booking Flow:
```
Main Dashboard
  → Tap "Consult Doctor" card
    → Doctor List Screen
      → Search/Filter doctors
        → Tap doctor card
          → Doctor Profile Screen
            → View details and reviews
              → Tap "Book Consultation"
                → Book Consultation Screen
                  → Select type, date, time
                    → Add symptoms (optional)
                      → Confirm booking
                        → Success message
                          → Return to dashboard
```

### View History Flow:
```
Main Dashboard
  → Navigate to app drawer/menu (future)
    OR access via notifications
      → Consultation History Screen
        → View Upcoming/Completed/Cancelled tabs
          → For Upcoming: Join call or cancel
          → For Completed: Rate doctor
            → Review Screen
              → Submit review
                → Success message
```

## 🔧 Service Layer (`doctor_consultation_service.dart`)

### Available Methods:

**Doctors:**
- `getAllDoctors()` - Fetch all available doctors
- `getDoctorsBySpecialty(specialty)` - Filter by specialty
- `searchDoctors(query)` - Search by name/specialty
- `getDoctorById(doctorId)` - Get single doctor details
- `getAllSpecialties()` - Get unique specialty list

**Consultations:**
- `bookConsultation(...)` - Create new appointment
- `getMyConsultations(status?)` - Get user's consultations
- `getUpcomingConsultations()` - Get future appointments only
- `cancelConsultation(consultationId)` - Cancel booking
- `updatePaymentStatus(...)` - Update payment info (Phase 2)
- `joinConsultation(consultationId)` - Get/generate meeting link

**Reviews:**
- `getDoctorReviews(doctorId)` - Fetch all reviews for a doctor
- `addReview(...)` - Submit new review (auto-verified)

**Prescriptions:**
- `getPrescription(consultationId)` - Get prescription for appointment
- `getMyPrescriptions()` - Get all user's prescriptions

**Time Slots:**
- `getAvailableTimeSlots(doctorId, date)` - Check availability
  - Filters out already booked slots
  - Returns time in 24-hour format
  - Frontend converts to 12-hour AM/PM display

## 📊 Data Models

### Doctor Model (`doctor.dart`)
```dart
- id, name, email, phone
- specialty, qualification
- experienceYears, consultationFee
- rating, totalConsultations, totalReviews
- profileImage, bio
- languages[] (array)
- hospitalAffiliation, licenseNumber
- isAvailable, isVerified
- Helper getters: languagesDisplay, experienceDisplay, feeDisplay, ratingDisplay
```

### Consultation Model (`consultation.dart`)
```dart
- id, doctorId, patientId
- appointmentDate, timeSlot
- status (scheduled, in_progress, completed, cancelled, no_show)
- consultationType (video, audio, chat)
- consultationFee, paymentStatus, paymentId
- meetingLink, durationMinutes
- startedAt, endedAt
- patientNotes, doctorNotes, symptoms, diagnosis
- Boolean helpers: isUpcoming, isPast, isCompleted, canJoin, isPaid
- Display formatters: statusDisplay, typeDisplay
```

### DoctorReview Model (`doctor_review.dart`)
```dart
- id, doctorId, patientId, consultationId
- rating (1-5)
- comment (optional)
- helpfulCount (for community voting)
- isVerified (true for actual patients)
- createdAt
```

### Prescription Model (`prescription.dart`)
```dart
- id, consultationId, doctorId, patientId
- medications[] (array of Medication objects)
- diagnosis, additionalNotes
- followUpDate
- fileUrl (for PDF download)
- createdAt

Medication sub-class:
- name, dosage, frequency, duration, instructions
```

## 🚀 Phase 1 vs Phase 2

### ✅ Phase 1 (Current Implementation):
- ✅ Browse doctors by specialty
- ✅ View doctor profiles and reviews
- ✅ Book consultations with date/time selection
- ✅ View consultation history (upcoming/completed/cancelled)
- ✅ Submit reviews and ratings
- ✅ View prescriptions
- ✅ Meeting link placeholder (shows in dialog)
- ✅ Payment status tracking (set to "pending")

### 🔮 Phase 2 (Future):
- 🔜 **Video Calling Integration:**
  - Add Agora Flutter SDK (`agora_rtc_engine` package)
  - Create VideoCallScreen with camera preview
  - Implement mute/unmute, camera on/off
  - Generate Agora tokens server-side
  - Track call duration
  - End call and update consultation status

- 🔜 **Payment Integration:**
  - Add Razorpay SDK (`razorpay_flutter` package)
  - Create payment orders server-side
  - Handle payment callbacks
  - Update payment_status to "paid"
  - Send email/SMS confirmations

- 🔜 **Prescription Upload:**
  - Doctor-side app/web interface
  - File picker for PDF/image upload
  - Upload to Supabase Storage
  - Generate prescription URL
  - Email prescription to patient

- 🔜 **Notifications:**
  - Appointment reminders (15 min before)
  - Doctor joins call notification
  - Prescription ready notification
  - Review reminder after completed consultation

## 🧪 Testing the Feature

### 1. Test Doctor Browsing:
1. Open app and login
2. Tap "Consult Doctor" card on dashboard
3. Verify all 6 doctors appear
4. Try searching for "Dr. Priya"
5. Test specialty filters (Gynecology, Pediatrics, etc.)

### 2. Test Doctor Profile:
1. Tap any doctor card
2. Verify profile loads with stats and reviews
3. Check hero animation works
4. Scroll to see full bio and reviews

### 3. Test Booking:
1. Tap "Book Consultation" on profile
2. Select consultation type (Video/Audio/Chat)
3. Pick a date from calendar
4. Verify time slots load
5. Select a time slot
6. Add symptoms (optional)
7. Tap "Confirm Booking"
8. Verify success message appears

### 4. Test Consultation History:
1. Navigate to Consultation History screen (add menu item later)
2. Check "Upcoming" tab shows booked consultation
3. Try "Join Call" button (should show meeting link dialog)
4. Try "Cancel" button (should prompt confirmation)
5. After cancellation, check "Cancelled" tab

### 5. Test Reviews:
1. Manually update a consultation status to "completed" in Supabase
2. In Consultation History → Completed tab
3. Tap "Rate Doctor"
4. Select star rating
5. Try quick tag chips
6. Submit review
7. Verify success message
8. Go back to doctor profile and verify review appears

## 🐛 Troubleshooting

### Issue: No doctors showing
**Solution:** 
- Verify you ran `video_consultation_database.sql` in Supabase
- Check Table Editor → doctors table has 6 rows
- Check Supabase logs for RLS policy errors

### Issue: No time slots available
**Solution:**
- Verify `doctor_time_slots` table has data
- Sample doctors have slots Mon-Sat, 9 AM - 5 PM
- Try selecting a weekday (not Sunday)
- Check consultation date is not in the past

### Issue: Booking fails
**Solution:**
- Verify user is authenticated (logged in)
- Check Supabase logs for insert errors
- Verify RLS policies are enabled on consultations table

### Issue: Reviews not appearing
**Solution:**
- Check `doctor_reviews` table in Supabase
- Verify `update_doctor_rating` trigger exists
- Check RLS policies allow public read access

## 📱 Adding to App Menu/Drawer

To access Consultation History from the app (future enhancement):

1. Create app drawer in `main.dart`
2. Add menu item: "My Consultations"
3. Navigate to `ConsultationHistoryScreen()`

Or add a notification icon in AppBar that shows upcoming consultations count.

## 💾 Database Maintenance

### Weekly Tasks:
- Review cancelled consultations
- Clean up old "pending" payment records
- Archive completed consultations older than 6 months

### Monthly Tasks:
- Analyze popular doctors and specialties
- Review average consultation duration
- Check for spam reviews (low helpful_count)

## 🔐 Security Notes

### RLS Policies Enabled:
- ✅ Patients can only view their own consultations
- ✅ Patients can only view their own prescriptions
- ✅ Anyone can view doctor profiles (public)
- ✅ Anyone can view reviews (public)
- ✅ Only authenticated users can book consultations
- ✅ Only patients who had consultations can submit verified reviews

### Data Validation:
- Consultation fees validated against doctor's fee
- Time slot availability checked before booking
- Duplicate reviews prevented (one per consultation)
- Rating constrained to 1-5 stars

## 📚 Next Steps

1. **Deploy Database:**
   - Run `video_consultation_database.sql` in Supabase SQL Editor
   - Verify all tables and sample data

2. **Test the App:**
   - Run app: `flutter run`
   - Login with test account
   - Navigate to "Consult Doctor"
   - Try booking a consultation

3. **Add Navigation:**
   - Add app drawer with "My Consultations" menu item
   - Or add notification bell icon in AppBar
   - Create route to ConsultationHistoryScreen

4. **Phase 2 Planning:**
   - Research Agora SDK documentation
   - Set up Razorpay merchant account
   - Design prescription upload interface
   - Create notification service

## 🎉 Feature Complete!

**Phase 1 Core Features:**
- ✅ 5 UI Screens
- ✅ 4 Data Models
- ✅ 1 Service Layer (500+ lines)
- ✅ 5 Database Tables
- ✅ 6 Sample Doctors
- ✅ Full CRUD Operations
- ✅ Search and Filtering
- ✅ Review System
- ✅ Time Slot Management
- ✅ Pink Aesthetic Design 💕

**Total Lines of Code:** ~2,500 lines
**Files Created:** 10 files
**Ready for Testing:** ✅ Yes!
