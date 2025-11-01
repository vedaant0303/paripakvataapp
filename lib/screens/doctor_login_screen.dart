import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'doctor_signup_screen.dart';

class DoctorLoginScreen extends StatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  State<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends State<DoctorLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _doctorIdController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isEmergencyMode = false; // Toggle between normal and emergency login

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _doctorIdController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic>? doctorResponse;

      if (_isEmergencyMode) {
        // Emergency login using Doctor ID provided by Paripakvata
        print(
            '🚨 Emergency login with Doctor ID: ${_doctorIdController.text.trim()}');

        // Query doctor by emergency_doctor_id
        doctorResponse = await Supabase.instance.client
            .from('doctors')
            .select()
            .eq('emergency_doctor_id',
                _doctorIdController.text.trim().toUpperCase())
            .maybeSingle();

        if (doctorResponse == null) {
          throw Exception(
              'Invalid Doctor ID. Please check your emergency credentials.');
        }

        print(
            '✅ Emergency login successful! Doctor: ${doctorResponse['name']}');
      } else {
        // Normal login using email and password
        print(
            '🔐 Attempting doctor login with: ${_emailController.text.trim()}');

        final authResponse =
            await Supabase.instance.client.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (authResponse.user == null) {
          throw Exception('Login failed');
        }

        print('✅ Auth successful! User ID: ${authResponse.user!.id}');

        // Get doctor profile
        print(
            '🔍 Looking for doctor profile with user_id: ${authResponse.user!.id}');

        doctorResponse = await Supabase.instance.client
            .from('doctors')
            .select()
            .eq('user_id', authResponse.user!.id)
            .maybeSingle();

        print('📋 Doctor profile query result: $doctorResponse');

        if (doctorResponse == null) {
          throw Exception(
              'Doctor profile not found. Please create a doctor account.');
        }
      }

      if (mounted) {
        // Save doctor session
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('doctor_id', doctorResponse['id'].toString());
        await prefs.setString('doctor_name', doctorResponse['name']);
        await prefs.setString('doctor_email', doctorResponse['email']);
        await prefs.setString('specialty', doctorResponse['specialty'] ?? '');
        await prefs.setString('user_role', 'doctor');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Welcome, Dr. ${doctorResponse['name']}!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to doctor dashboard
        Navigator.pushReplacementNamed(
          context,
          '/doctor-dashboard',
          arguments: {
            'doctor_id': doctorResponse['id'].toString(),
            'doctor_name': doctorResponse['name'],
            'specialty': doctorResponse['specialty'] ?? '',
            'email': doctorResponse['email'],
          },
        );
      }
    } on AuthException catch (error) {
      print('❌ Auth Exception: ${error.message}');
      print('❌ Status Code: ${error.statusCode}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${error.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('❌ Login error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Login failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFFFF9C4),
              Color(0xFFF3E5F5),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  padding: const EdgeInsets.all(32.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo and Title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/icon/app_icon.png',
                              width: 50,
                              height: 50,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Paripakvata',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C5F2D),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Doctor Icon
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2C5F2D), Color(0xFF1B4332)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2C5F2D).withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.medical_services,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        const Text(
                          '🩺 Doctor Login',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C5F2D),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Access patient records and track progress',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Emergency Mode Toggle
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _isEmergencyMode
                                ? Colors.red.shade50
                                : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: _isEmergencyMode
                                  ? Colors.red.shade200
                                  : Colors.blue.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isEmergencyMode
                                    ? Icons.emergency
                                    : Icons.login,
                                color: _isEmergencyMode
                                    ? Colors.red.shade700
                                    : Colors.blue.shade700,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isEmergencyMode
                                          ? '🚨 Emergency Access'
                                          : '🔐 Regular Login',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: _isEmergencyMode
                                            ? Colors.red.shade700
                                            : Colors.blue.shade700,
                                      ),
                                    ),
                                    Text(
                                      _isEmergencyMode
                                          ? 'Using Paripakvata Doctor ID'
                                          : 'Using Email & Password',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _isEmergencyMode,
                                onChanged: (value) {
                                  setState(() {
                                    _isEmergencyMode = value;
                                  });
                                },
                                activeColor: Colors.red.shade700,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Conditional Fields based on mode
                        if (!_isEmergencyMode) ...[
                          // Regular Login Fields
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email Address',
                            hint: 'doctor@example.com',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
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
                          const SizedBox(height: 20),
                          _buildTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Enter your password',
                            icon: Icons.lock,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                        ] else ...[
                          // Emergency Login Fields
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.info_outline,
                                        color: Colors.red.shade700, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Emergency access is for authorized personnel only',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildTextField(
                            controller: _doctorIdController,
                            label: 'Doctor ID (Provided by Paripakvata)',
                            hint: 'e.g., DR-EMG-12345',
                            icon: Icons.badge,
                            keyboardType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your emergency Doctor ID';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 32),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C5F2D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 5,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    _isEmergencyMode
                                        ? '🚨 Emergency Login'
                                        : 'Login as Doctor',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Sign Up Link
                        Center(
                          child: TextButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const DoctorSignupScreen(),
                                      ),
                                    );
                                  },
                            child: RichText(
                              text: const TextSpan(
                                text: 'Don\'t have an account? ',
                                style: TextStyle(color: Colors.black87),
                                children: [
                                  TextSpan(
                                    text: 'Create Doctor Account',
                                    style: TextStyle(
                                      color: Color(0xFF2C5F2D),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Back to Patient Login
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              '/role-selection',
                            );
                          },
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Back to Patient Login'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF2C5F2D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF2C5F2D)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C5F2D),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFF2C5F2D),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.red),
            ),
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
