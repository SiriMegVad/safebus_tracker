import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class BiometricPromptWidget extends StatelessWidget {
  final Function() onBiometricLogin;
  final Function() onSkip;
  final String biometricType;

  const BiometricPromptWidget({
    super.key,
    required this.onBiometricLogin,
    required this.onSkip,
    required this.biometricType,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF334155) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 10.w,
              height: 1.w,
              margin: EdgeInsets.only(bottom: 4.h),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(0.5.w),
              ),
            ),

            // Biometric Icon
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color:
                    (isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB))
                        .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: biometricType == 'face' ? 'face' : 'fingerprint',
                  size: 10.w,
                  color: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                ),
              ),
            ),

            SizedBox(height: 3.h),

            // Title
            Text(
              'Enable ${biometricType == 'face' ? 'Face ID' : 'Fingerprint'}',
              style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF111827),
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 2.h),

            // Description
            Text(
              'Use ${biometricType == 'face' ? 'Face ID' : 'your fingerprint'} to sign in quickly and securely to SafeBus Tracker.',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color:
                    isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 4.h),

            // Enable Button
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onBiometricLogin();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3.w),
                  ),
                ),
                child: Text(
                  'Enable ${biometricType == 'face' ? 'Face ID' : 'Fingerprint'}',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.02,
                  ),
                ),
              ),
            ),

            SizedBox(height: 2.h),

            // Skip Button
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                onSkip();
              },
              child: Text(
                'Skip for now',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF6B7280),
                ),
              ),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}