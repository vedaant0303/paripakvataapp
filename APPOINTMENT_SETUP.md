# Appointment Reminder Feature - Setup Instructions

## Database Setup

You need to run the following SQL commands in your Supabase SQL Editor to create the appointments table:

```sql
-- Create appointments table
CREATE TABLE appointments (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  title TEXT NOT NULL,
  doctor_name TEXT NOT NULL,
  location TEXT,
  appointment_date TIMESTAMP WITH TIME ZONE NOT NULL,
  appointment_time TEXT NOT NULL,
  notes TEXT,
  reminder_enabled BOOLEAN DEFAULT true,
  email_reminder_sent BOOLEAN DEFAULT FALSE,
  email_arrival_sent BOOLEAN DEFAULT FALSE,
  last_notification_sent TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;

-- Create policy to allow users to read their own data
CREATE POLICY "Users can view own appointments" ON appointments
  FOR SELECT USING (auth.uid() = user_id);

-- Create policy to allow users to insert their own data
CREATE POLICY "Users can insert own appointments" ON appointments
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Create policy to allow users to update their own data
CREATE POLICY "Users can update own appointments" ON appointments
  FOR UPDATE USING (auth.uid() = user_id);

-- Create policy to allow users to delete their own data
CREATE POLICY "Users can delete own appointments" ON appointments
  FOR DELETE USING (auth.uid() = user_id);

-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_appointments_reminder_enabled 
ON appointments(reminder_enabled) 
WHERE reminder_enabled = true;

CREATE INDEX IF NOT EXISTS idx_appointments_user_date 
ON appointments(user_id, appointment_date);
```

## Android Setup (For Notifications)

1. Open `android/app/src/main/AndroidManifest.xml`
2. Add the following permissions inside the `<manifest>` tag:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

3. Inside the `<application>` tag, add:

```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

## iOS Setup (For Notifications)

No additional setup required for basic notifications. The app will request permissions at runtime.

## Features Implemented

### 1. **Appointment Management**
- ✅ Create new appointments with details:
  - Title
  - Doctor name
  - Location (optional)
  - Date and time
  - Notes (optional)
  - Reminder toggle

### 2. **Appointment List**
- ✅ View all appointments separated into:
  - Upcoming appointments
  - Past appointments
- ✅ Beautiful card-based UI with color coding
- ✅ Shows reminder status for each appointment

### 3. **Edit & Delete**
- ✅ Edit existing appointments
- ✅ Delete appointments with confirmation
- ✅ Automatic notification rescheduling on edit

### 4. **Local Notifications**
- ✅ **30-minute warning**: Get notified 30 minutes before appointment
- ✅ **Exact time notification**: Get notified when appointment time arrives
- ✅ Works even when app is closed
- ✅ Notifications can be enabled/disabled per appointment

### 5. **Database Integration**
- ✅ All appointments stored in Supabase
- ✅ Real-time sync across devices
- ✅ Row-level security (users can only see their own appointments)

## How to Use

1. **Run the SQL commands** in your Supabase project
2. **Update AndroidManifest.xml** for Android notifications
3. **Run the app**: `flutter run`
4. **Create appointments** from the dashboard
5. **Receive notifications** when appointment time approaches

## Notification Behavior

- Notifications are scheduled when an appointment is created
- If you edit an appointment, notifications are automatically rescheduled
- Notifications only fire for future appointments
- Two notifications per appointment:
  - 30 minutes before the appointment
  - At the exact appointment time

## Testing Notifications

For testing, you can:
1. Create an appointment 2-3 minutes in the future
2. The 30-minute warning won't fire (since it would be in the past)
3. But the exact-time notification will fire when the time arrives
4. Check your device notification panel

## Troubleshooting

- **Notifications not appearing**: Check app permissions in device settings
- **Database errors**: Ensure SQL commands were run successfully in Supabase
- **Build errors**: Run `flutter clean` then `flutter pub get`
