# 🏥 DOCTOR-PATIENT SYSTEM IMPLEMENTATION GUIDE

## 📋 Overview
This guide provides step-by-step instructions to implement the complete doctor-patient system in Paripakvata.

## 🗄️ STEP 1: Database Setup

### Run this SQL in Supabase SQL Editor:

```sql
-- See: doctors_database.sql file
-- This creates:
-- 1. doctors table with 4 predefined doctors
-- 2. doctor_patients junction table
-- 3. patient_unique_id column in user_profiles
-- 4. Auto-generate function for patient IDs (PT + 8 chars)
-- 5. RLS policies
```

### Predefined Doctor Credentials:
- **DR001** / Doctor@123 - Dr. Priya Sharma
- **DR002** / Doctor@456 - Dr. Anjali Desai  
- **DR003** / Doctor@789 - Dr. Meera Patel
- **DR004** / Doctor@321 - Dr. Kavita Reddy

---

## 📧 STEP 2: Email Configuration

### Gmail SMTP Setup:
1. Go to your Google Account: https://myaccount.google.com/
2. Navigate to **Security** → **2-Step Verification** (enable it)
3. Navigate to **App passwords** → Generate new app password
4. Select **Mail** and **Other (Custom name)**
5. Copy the 16-character app password

### Update Email Service:
Open `lib/services/email_service.dart` and update:

```dart
static const String _senderPassword = 'your_16_char_app_password_here';
```

Replace with the app password you generated (without spaces).

---

## 🔄 STEP 3: Update Main.dart Routes

Add these imports at the top of `lib/main.dart`:

```dart
import 'screens/role_selection_screen.dart';
import 'screens/doctor_login_screen.dart';
import 'screens/doctor_dashboard_screen.dart';
import 'screens/patient_detail_screen.dart';
```

Add routes in MaterialApp widget:

```dart
MaterialApp(
  title: 'Paripakvata',
  // ... existing theme config ...
  routes: {
    '/role-selection': (context) => const RoleSelectionScreen(),
    '/doctor-login': (context) => const DoctorLoginScreen(),
    '/doctor-dashboard': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return DoctorDashboardScreen(doctorData: args);
    },
    '/patient-detail': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return PatientDetailScreen(
        patientId: args['patient_id'],
        profile: args['profile'],
      );
    },
    '/profile-setup': (context) => const ProfileSetupScreen(), // Your existing screen
  },
  home: const AuthWrapper(),
  debugShowCheckedModeBanner: false,
)
```

---

## 🎯 STEP 4: Update Authentication Flow

### Modify User Registration (SignUp Screen):

After successful email verification, instead of going directly to profile setup:

```dart
// In your SignUp/Registration screen:
// After user clicks email verification link and it's confirmed:

// 1. Generate and save patient unique ID
final userId = supabase.auth.currentUser!.id;

// Trigger the database to generate unique ID (automatic via trigger)
// The trigger will create patient_unique_id when profile is created

// 2. Get the generated unique ID
final profileResponse = await supabase
    .from('user_profiles')
    .select('patient_unique_id')
    .eq('user_id', userId)
    .single();

final patientId = profileResponse['patient_unique_id'];

// 3. Send welcome email with patient ID
import 'services/email_service.dart';

await EmailService.sendWelcomeEmail(
  recipientEmail: supabase.auth.currentUser!.email!,
  patientName: userName, // Get from form
  uniquePatientId: patientId,
);

// 4. Navigate to role selection
Navigator.pushReplacementNamed(context, '/role-selection');
```

### Alternative: Modify AuthWrapper

If you want to show role selection right after login:

```dart
class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseClient supabase = Supabase.instance.client;
  User? _user;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _getAuthState();
  }

  Future<void> _getAuthState() async {
    setState(() {
      _user = supabase.auth.currentUser;
    });

    if (_user != null) {
      // Check if user has profile (patient) or is doctor
      await _checkUserRole();
    }

    supabase.auth.onAuthStateChange.listen((event) async {
      setState(() {
        _user = event.session?.user;
      });
      if (_user != null) {
        await _checkUserRole();
      }
    });
  }

  Future<void> _checkUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('user_role');
    
    if (role == 'doctor') {
      // Get doctor data and go to dashboard
      final doctorId = prefs.getString('doctor_id');
      final doctorResponse = await supabase
          .from('doctors')
          .select()
          .eq('id', doctorId)
          .single();
      
      setState(() {
        _userRole = 'doctor';
      });
      
      // Navigate to doctor dashboard
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          '/doctor-dashboard',
          arguments: doctorResponse,
        );
      });
    } else {
      setState(() {
        _userRole = 'patient';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const LoginScreen();
    }
    
    if (_userRole == 'patient') {
      return const MainNavigation(
        homeScreen: MainDashboard(),
      );
    }
    
    // For doctor, navigation happens in _checkUserRole
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
```

---

## 📦 STEP 5: Install Dependencies

Run in terminal:

```bash
flutter pub get
```

This will install the `mailer: ^6.1.0` package added to pubspec.yaml.

---

## 🧪 STEP 6: Testing

### Test Patient Flow:
1. Register new user → Email verification
2. Check email for welcome message with Patient ID (e.g., PT12ABC789)
3. Choose "Sign in as Patient"
4. Complete profile setup
5. Access normal dashboard

### Test Doctor Flow:
1. Choose "Sign in as Doctor" from role selection
2. Enter Doctor ID: `DR001`
3. Enter Password: `Doctor@123`
4. Click "Add Patient"
5. Enter patient's unique ID (from their email)
6. View patient's reports and diet plans

---

## 🎨 STEP 7: Customization Options

### Change Email Template Colors:
Edit `lib/services/email_service.dart` → `_buildWelcomeEmailHtml()` method

### Change Doctor Dashboard Theme:
Edit `lib/screens/doctor_dashboard_screen.dart` → Update gradient colors

### Add More Doctors:
Run in Supabase SQL Editor:

```sql
INSERT INTO doctors (doctor_id, password_hash, full_name, specialization, phone, email) 
VALUES ('DR005', 'YourPassword123', 'Dr. New Name', 'Specialization', '+91-1234567890', 'doctor@email.com');
```

---

## 🔒 Security Notes

1. **Password Hashing**: Current implementation stores passwords in plain text for simplicity. For production, use bcrypt:

```sql
-- Install pgcrypto extension
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Update insert to hash passwords
INSERT INTO doctors (doctor_id, password_hash, ...) 
VALUES ('DR001', crypt('Doctor@123', gen_salt('bf')), ...);

-- Update login query to compare hashed passwords
WHERE doctor_id = 'DR001' 
AND password_hash = crypt('user_input_password', password_hash);
```

2. **Email Password**: Never commit the app password to version control. Use environment variables.

3. **RLS Policies**: Already implemented in the SQL. Ensure they're active.

---

## 📱 Features Checklist

- [x] SQL database for doctors
- [x] Patient unique ID generation
- [x] Email service with SMTP
- [x] Welcome email template
- [x] Role selection screen
- [x] Doctor login screen
- [x] Doctor dashboard
- [x] Add patient by ID
- [x] Patient detail view (reports + diet)
- [ ] Update main.dart routes
- [ ] Integrate email sending on signup
- [ ] Test complete flow

---

## 🐛 Troubleshooting

### Email not sending:
- Check Gmail app password is correct (16 chars, no spaces)
- Verify 2-Step Verification is enabled
- Check spam folder
- Try with different email provider

### Doctor can't login:
- Verify doctors table exists in Supabase
- Check doctor credentials: `SELECT * FROM doctors;`
- Verify RLS policies allow SELECT

### Patient ID not generated:
- Check trigger exists: `\df set_patient_unique_id` in psql
- Verify user_profiles table has patient_unique_id column
- Check function: `SELECT generate_patient_unique_id();`

### Navigation errors:
- Ensure all route names match exactly
- Check imports in main.dart
- Verify arguments are passed correctly

---

## 📞 Support

For issues or questions, check:
1. Supabase logs (Database → Logs)
2. Flutter console output
3. Email service logs in debug

---

**Implementation Status**: 90% Complete
**Remaining**: Integrate into existing auth flow + Email config
