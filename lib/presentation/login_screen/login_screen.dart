import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/biometric_prompt_widget.dart';
import './widgets/login_form_widget.dart';
import './widgets/role_selector_widget.dart';
import './widgets/social_login_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  int _selectedRoleIndex = 0;
  bool _isLoading = false;
  bool _showBiometricPrompt = false;
  String _biometricType = 'fingerprint';
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<String> _roles = ['Parent', 'Driver/Conductor', 'Admin'];
  final List<Map<String, dynamic>> _mockCredentials = [
    {
      "role": "Parent",
      "email": "parent@safebus.com",
      "password": "parent123",
      "route": "/parent-dashboard"
    },
    {
      "role": "Driver/Conductor",
      "email": "driver@safebus.com",
      "password": "driver123",
      "route": "/driver-dashboard"
    },
    {
      "role": "Admin",
      "email": "admin@safebus.com",
      "password": "admin123",
      "route": "/admin-dashboard"
    }
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkBiometricAvailability();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _checkBiometricAvailability() {
    setState(() {
      _biometricType = Theme.of(context).platform == TargetPlatform.iOS
          ? 'face'
          : 'fingerprint';
    });
  }

  Future<void> _handleLogin(String email, String password) async {
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    final selectedRole = _roles[_selectedRoleIndex];
    final mockCred = _mockCredentials.firstWhere(
      (cred) => cred['role'] == selectedRole,
      orElse: () => {},
    );

    if (mockCred.isNotEmpty &&
        email.toLowerCase() == mockCred['email'] &&
        password == mockCred['password']) {
      if (selectedRole == 'Driver/Conductor') {
        final currentHour = DateTime.now().hour;
        if (currentHour < 6 || currentHour > 20) {
          _showErrorDialog('Access Restricted',
              'Driver access is only allowed during scheduled hours (6:00 AM - 8:00 PM).');
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      HapticFeedback.mediumImpact();
      setState(() {
        _isLoading = false;
        _showBiometricPrompt = true;
      });

      _showBiometricBottomSheet(mockCred['route']);
    } else {
      _showErrorDialog('Login Failed',
          'Invalid credentials. Please check your email/phone and password.\n\nDemo Credentials:\n${mockCred['email'] ?? 'N/A'}\nPassword: ${mockCred['password'] ?? 'N/A'}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    HapticFeedback.mediumImpact();
    setState(() {
      _isLoading = false;
    });

    final route = _mockCredentials[_selectedRoleIndex]['route'];
    Navigator.pushReplacementNamed(context, route);
  }

  void _showBiometricBottomSheet(String route) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => BiometricPromptWidget(
        biometricType: _biometricType,
        onBiometricLogin: () async {
          Navigator.of(context).pop();
          await _simulateBiometricAuth();
          Navigator.pushReplacementNamed(context, route);
        },
        onSkip: () {
          Navigator.of(context).pop();
          Navigator.pushReplacementNamed(context, route);
        },
      ),
    );
  }

  Future<void> _simulateBiometricAuth() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    HapticFeedback.mediumImpact();
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              size: 6.w,
              color: const Color(0xFFDC2626),
            ),
            SizedBox(width: 2.w),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFFAFAFA),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 8.h),
                      Center(
                        child: Container(
                          width: 25.w,
                          height: 25.w,
                          decoration: BoxDecoration(
                            color: (isDark
                                    ? const Color(0xFF3B82F6)
                                    : const Color(0xFF2563EB))
                                .withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: CustomIconWidget(
                              iconName: 'directions_bus',
                              size: 12.w,
                              color: isDark
                                  ? const Color(0xFF3B82F6)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'SafeBus Tracker',
                        style: GoogleFonts.inter(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? Colors.white : const Color(0xFF111827),
                          letterSpacing: -0.02,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Secure school transportation tracking',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 6.h),
                      RoleSelectorWidget(
                        selectedRoleIndex: _selectedRoleIndex,
                        onRoleChanged: (index) {
                          if (!_isLoading) {
                            setState(() {
                              _selectedRoleIndex = index;
                            });
                          }
                        },
                        roles: _roles,
                      ),
                      SizedBox(height: 4.h),
                      LoginFormWidget(
                        selectedRole: _roles[_selectedRoleIndex],
                        onLogin: _handleLogin,
                        isLoading: _isLoading,
                      ),
                      SizedBox(height: 4.h),
                      SocialLoginWidget(
                        onGoogleLogin: _handleGoogleLogin,
                        isLoading: _isLoading,
                      ),
                      const Spacer(),
                      SizedBox(height: 4.h),
                      Center(
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  _showContactSchoolDialog();
                                },
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? const Color(0xFFCBD5E1)
                                    : const Color(0xFF6B7280),
                              ),
                              children: [
                                const TextSpan(text: 'New user? '),
                                TextSpan(
                                  text: 'Contact School',
                                  style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? const Color(0xFF3B82F6)
                                        : const Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showContactSchoolDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        titlePadding: EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: EdgeInsets.fromLTRB(20, 0, 20, 10),
        actionsPadding: EdgeInsets.only(right: 10, bottom: 10),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'school',
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF3B82F6)
                  : const Color(0xFF2563EB),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'New User Registration',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(
          'To get access to SafeBus Tracker, please contact your school administration office. They will provide you with login credentials and help you set up your account.',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
