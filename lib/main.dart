import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Temporarily disabled until localization files generate
import 'providers/language_provider.dart';
import 'services/email_service.dart';
import 'screens/scan_report_screen_new.dart';
import 'screens/chat_screen.dart';
import 'screens/appointment_screen.dart';
import 'screens/diet_planner_screen.dart';
// import 'screens/pregnancy_tracker_screen.dart'; // REMOVED - User requested pregnancy features removal
import 'screens/doctor_list_screen.dart';
import 'screens/mental_health_dashboard_screen.dart';
import 'screens/music_therapy_screen.dart';
import 'screens/yoga_list_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/doctor_login_screen.dart';
import 'screens/doctor_signup_screen.dart';
import 'screens/doctor_dashboard_screen.dart';
import 'screens/patient_detail_screen.dart';
import 'widgets/dashboard_card.dart';
import 'widgets/custom_app_bar.dart';
import 'widgets/translated_text.dart';
import 'widgets/main_navigation.dart';
import 'utils/app_colors.dart';
import 'utils/daily_thoughts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with your credentials
  await Supabase.initialize(
    url: 'https://uuoepevgxnqiqywcvyzj.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV1b2VwZXZneG5xaXF5d2N2eXpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk3NjQ4MjAsImV4cCI6MjA3NTM0MDgyMH0.ZabCtYSpdYRPrGuvOTnwV_NUKPetZfw32dVkkQf-RHQ',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'Paripakvata',
          locale: languageProvider.locale,
          localizationsDelegates: const [
            // AppLocalizations.delegate, // Temporarily disabled until localization files generate
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('hi'),
            Locale('ta'),
            Locale('te'),
            Locale('bn'),
            Locale('mr'),
            Locale('gu'),
            Locale('kn'),
            Locale('ml'),
            Locale('pa'),
            Locale('ur'),
          ],
          theme: ThemeData(
            primarySwatch: Colors.teal,
            primaryColor: AppColors.deepTeal,
            scaffoldBackgroundColor: AppColors.scaffoldBackground,
            fontFamily: 'Roboto',
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.deepTeal,
              primary: AppColors.deepTeal,
              secondary: AppColors.softTeal,
              background: AppColors.scaffoldBackground,
              surface: AppColors.cardBackground,
            ),
            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: AppColors.cardBackground,
            ),
            appBarTheme: AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.deepTeal,
              titleTextStyle: TextStyle(
                color: AppColors.deepTeal,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepTeal,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.sage),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.sage),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.deepTeal, width: 2),
              ),
            ),
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              backgroundColor: AppColors.deepTeal,
              foregroundColor: Colors.white,
            ),
          ),
          home: const AuthWrapper(),
          routes: {
            '/role-selection': (context) => const RoleSelectionScreen(),
            '/patient-auth': (context) => const LoginScreen(),
            '/patient-dashboard': (context) => const MainNavigation(
                  homeScreen: MainDashboard(),
                ),
            '/doctor-login': (context) => const DoctorLoginScreen(),
            '/doctor-dashboard': (context) {
              final args = ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
              return DoctorDashboardScreen(doctorData: args);
            },
            '/patient-detail': (context) {
              final args = ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
              return PatientDetailScreen(
                patientId: args['patient_id'],
                profile: args['profile'],
              );
            },
          },
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseClient supabase = Supabase.instance.client;
  User? _user;
  bool _isLoading = true;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _getAuthState();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _getAuthState() async {
    if (mounted) {
      setState(() {
        _user = supabase.auth.currentUser;
      });
    }

    _authSubscription = supabase.auth.onAuthStateChange.listen((event) async {
      if (mounted) {
        setState(() {
          _user = event.session?.user;
        });

        // Check if user is a doctor
        if (_user != null) {
          final prefs = await SharedPreferences.getInstance();
          final userRole = prefs.getString('user_role');

          if (userRole == 'doctor' && mounted) {
            final doctorId = prefs.getString('doctor_id');
            final doctorName = prefs.getString('doctor_name');
            final specialty = prefs.getString('specialty');

            Navigator.of(context).pushReplacementNamed(
              '/doctor-dashboard',
              arguments: {
                'doctor_id': doctorId,
                'doctor_name': doctorName,
                'specialty': specialty,
              },
            );
          }
        }
      }
    });

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return _user == null
        ? const RoleSelectionScreen()
        : const MainNavigation(
            homeScreen: MainDashboard(),
          );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response.user == null) {
        throw AuthException('Login failed');
      }

      // Save patient role after successful login
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', 'patient');

      if (mounted) {
        // Navigate to patient dashboard
        Navigator.of(context).pushReplacementNamed('/patient-dashboard');
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Logo/Header
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(70),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFB6C1).withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const TranslatedText(
                    'Paripakvata',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepTeal,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TranslatedText(
                    'Your Personal Health Companion 💕',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Email Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.softTeal.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        labelStyle: TextStyle(color: Colors.grey[600]),
                        prefixIcon: const Icon(
                          Icons.email_rounded,
                          color: AppColors.deepTeal,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Password Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.softTeal.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: TextStyle(color: Colors.grey[600]),
                        prefixIcon: const Icon(
                          Icons.lock_rounded,
                          color: AppColors.deepTeal,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Login Button
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: AppColors.tealGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepTeal.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const TranslatedText(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TranslatedText(
                        "Don't have an account?",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SignUpScreen(),
                                  ),
                                );
                              },
                        child: const TranslatedText(
                          'Sign Up',
                          style: TextStyle(
                            color: AppColors.deepTeal,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _pregnancyController = TextEditingController();

  bool _isLoading = false;
  bool _isPregnant = false;

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // First create auth user
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (authResponse.user != null) {
        // Create profile - the patient_unique_id will be auto-generated by trigger
        await Supabase.instance.client.from('user_profiles').insert({
          'user_id': authResponse.user!.id,
          'email': _emailController.text.trim(),
          'full_name': _nameController.text.trim(),
          'age': int.tryParse(_ageController.text) ?? 0,
          'height': double.tryParse(_heightController.text) ?? 0.0,
          'weight': double.tryParse(_weightController.text) ?? 0.0,
          'current_disease': _diseaseController.text.trim().isEmpty
              ? null
              : _diseaseController.text.trim(),
          'allergies': _allergiesController.text.trim().isEmpty
              ? null
              : _allergiesController.text.trim(),
          'is_pregnant': _isPregnant,
          'pregnancy_months': _isPregnant
              ? (int.tryParse(_pregnancyController.text) ?? 0)
              : null,
          'created_at': DateTime.now().toIso8601String(),
        });

        // Fetch the generated patient ID
        final profileResponse = await Supabase.instance.client
            .from('user_profiles')
            .select('patient_unique_id')
            .eq('user_id', authResponse.user!.id)
            .single();

        final patientId = profileResponse['patient_unique_id'] as String?;

        // Send welcome email with patient ID
        if (patientId != null) {
          await EmailService.sendWelcomeEmail(
            recipientEmail: _emailController.text.trim(),
            patientName: _nameController.text.trim(),
            uniquePatientId: patientId,
          );
        }

        // Show success message and navigate back to let AuthWrapper handle role selection
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Account created! Your Patient ID: ${patientId ?? "Pending"}\nCheck your email for details.',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );

          // Pop back to let AuthWrapper handle navigation to role selection
          Navigator.of(context).pop();
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Fill in your health details to get started',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 30),

                // Personal Information Section
                _buildSectionHeader('Personal Information'),
                _buildTextField(_nameController, 'Full Name', Icons.person,
                    (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                }),
                const SizedBox(height: 15),
                _buildTextField(_emailController, 'Email', Icons.email,
                    (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                }, TextInputType.emailAddress),
                const SizedBox(height: 15),
                _buildTextField(_passwordController, 'Password', Icons.lock,
                    (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                }, null, true),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                        child: _buildTextField(
                            _ageController, 'Age', Icons.cake, (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter age';
                      }
                      final age = int.tryParse(value);
                      if (age == null || age < 1 || age > 120) {
                        return 'Please enter valid age';
                      }
                      return null;
                    }, TextInputType.number)),
                    const SizedBox(width: 15),
                    Expanded(
                        child: _buildTextField(
                            _heightController, 'Height (cm)', Icons.height,
                            (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter height';
                      }
                      final height = double.tryParse(value);
                      if (height == null || height < 50 || height > 250) {
                        return 'Please enter valid height';
                      }
                      return null;
                    }, TextInputType.number)),
                    const SizedBox(width: 15),
                    Expanded(
                        child: _buildTextField(_weightController, 'Weight (kg)',
                            Icons.monitor_weight, (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter weight';
                      }
                      final weight = double.tryParse(value);
                      if (weight == null || weight < 20 || weight > 300) {
                        return 'Please enter valid weight';
                      }
                      return null;
                    }, TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 30),

                // Health Information Section
                _buildSectionHeader('Health Information (Optional)'),
                _buildTextField(_diseaseController, 'Current Disease (if any)',
                    Icons.medical_services, null),
                const SizedBox(height: 15),
                _buildTextField(_allergiesController, 'Allergies (if any)',
                    Icons.warning, null),
                const SizedBox(height: 15),

                // Pregnancy Information
                Row(
                  children: [
                    Checkbox(
                      value: _isPregnant,
                      onChanged: _isLoading
                          ? null
                          : (value) {
                              setState(() {
                                _isPregnant = value!;
                              });
                            },
                    ),
                    const Text('Are you pregnant?'),
                  ],
                ),
                if (_isPregnant) ...[
                  const SizedBox(height: 15),
                  _buildTextField(
                      _pregnancyController,
                      'Pregnancy Duration (months)',
                      Icons.calendar_today, (value) {
                    if (_isPregnant && (value == null || value.isEmpty)) {
                      return 'Please enter pregnancy duration';
                    }
                    final months = int.tryParse(value ?? '');
                    if (_isPregnant &&
                        (months == null || months < 1 || months > 10)) {
                      return 'Please enter valid months (1-10)';
                    }
                    return null;
                  }, TextInputType.number),
                ],
                const SizedBox(height: 40),

                // Sign Up Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF667EEA),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon, String? Function(String?)? validator,
      [TextInputType? keyboardType, bool isPassword = false]) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        enabled: !_isLoading,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }
}

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _appointmentCount = 0;
  int _reportCount = 0;
  int _healthScore = 100;
  bool _isLoading = true;
  String? _patientId;

  @override
  void initState() {
    super.initState();
    _loadDashboardStats();
  }

  Future<void> _loadDashboardStats() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;

      if (userId != null) {
        // Get patient unique ID
        final profileResponse = await supabase
            .from('user_profiles')
            .select('patient_unique_id')
            .eq('user_id', userId)
            .maybeSingle();

        // Count appointments for the current user
        final appointmentsResponse = await supabase
            .from('appointments')
            .select('id')
            .eq('user_id', userId);

        // Count scan reports for the current user
        final reportsResponse = await supabase
            .from('scan_reports')
            .select('id')
            .eq('user_id', userId);

        // Calculate health score based on activity
        // Simple calculation: check if user has completed exercises, appointments, etc.
        int healthScore = 100;

        setState(() {
          _patientId = profileResponse?['patient_unique_id'];
          _appointmentCount = (appointmentsResponse as List).length;
          _reportCount = (reportsResponse as List).length;
          _healthScore = healthScore;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading dashboard stats: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to language changes to rebuild the dashboard
    context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Use Custom App Bar
          const CustomAppBar(),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0,
                    100.0), // Added bottom padding for nav bar
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.tealGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.softTeal.withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    'assets/icon/app_icon.png',
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${DailyThoughts.getThoughtOfTheDay().emoji} ${DailyThoughts.getThoughtOfTheDay().thought}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Your Health Journey',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.event_available,
                                    color: AppColors.deepTeal, size: 18),
                                const SizedBox(width: 4),
                                const Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appointments',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isLoading
                                            ? '...'
                                            : '$_appointmentCount',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF333333),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.description,
                                    color: AppColors.deepTeal, size: 18),
                                const SizedBox(width: 4),
                                const Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Reports',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isLoading ? '...' : '$_reportCount',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF333333),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Health Tip of the Day Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFFF9E6),
                            const Color(0xFFFFE8CC),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFD699),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.lightbulb_outline,
                              color: Color(0xFFFF9800),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '💡 Health Tip of the Day',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFE65100),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Stay hydrated! Drink at least 8 glasses of water daily',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5D4037),
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // New Dashboard Cards with Animations
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.0,
                      children: [
                        // Scanner - Soft Teal
                        DashboardCard(
                          title: 'Scan Report',
                          subtitle: 'Analyze health reports',
                          icon: Icons.document_scanner_rounded,
                          gradientColors: AppColors.scannerColors,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ScanReportScreen(),
                              ),
                            );
                            // Refresh stats when returning from scan report screen
                            _loadDashboardStats();
                          },
                        ),

                        // AI Gynaecologist - Lavender
                        DashboardCard(
                          title: 'AI Gynaecologist',
                          subtitle: 'Chat with AI assistant',
                          icon: Icons.chat_bubble_rounded,
                          gradientColors: AppColors.aiColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ChatScreen(),
                              ),
                            );
                          },
                        ),

                        // Diet Planner - Mint
                        DashboardCard(
                          title: 'Diet Planner',
                          subtitle: 'Nutrition & meal plans',
                          icon: Icons.restaurant_menu_rounded,
                          gradientColors: AppColors.dietColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DietPlannerScreen(),
                              ),
                            );
                          },
                        ),

                        // Yoga - Sky Blue
                        DashboardCard(
                          title: 'Yoga',
                          subtitle: 'Relaxation & wellness',
                          icon: Icons.self_improvement_rounded,
                          gradientColors: AppColors.exerciseColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const YogaListScreen(),
                              ),
                            );
                          },
                        ),

                        // Appointments - Peach
                        DashboardCard(
                          title: 'Appointments',
                          subtitle: 'Book & manage visits',
                          icon: Icons.calendar_month_rounded,
                          gradientColors: AppColors.appointmentColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AppointmentScreen(),
                              ),
                            );
                          },
                        ),

                        // Journal - Lavender
                        DashboardCard(
                          title: 'Journal',
                          subtitle: 'Write your thoughts',
                          icon: Icons.edit_note_rounded,
                          gradientColors: AppColors.mentalHealthColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const JournalScreen(),
                              ),
                            );
                          },
                        ),

                        // Mental Health - Lavender
                        DashboardCard(
                          title: 'Mental Health',
                          subtitle: 'Mindfulness & support',
                          icon: Icons.psychology_rounded,
                          gradientColors: AppColors.mentalHealthColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MentalHealthDashboardScreen(),
                              ),
                            );
                          },
                        ),

                        // Music Therapy - Mint
                        DashboardCard(
                          title: 'Music Therapy',
                          subtitle: 'Healing sounds',
                          icon: Icons.music_note_rounded,
                          gradientColors: AppColors.musicColors,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MusicTherapyScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
