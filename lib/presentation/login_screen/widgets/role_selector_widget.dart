import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';

class RoleSelectorWidget extends StatelessWidget {
  final int selectedRoleIndex;
  final Function(int) onRoleChanged;
  final List<String> roles;

  const RoleSelectorWidget({
    super.key,
    required this.selectedRoleIndex,
    required this.onRoleChanged,
    required this.roles,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    final backgroundColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6);
    final textPrimary = isDark ? Colors.white : const Color(0xFF111827);
    final textSecondary =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);

    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(3.w),
      ),
      child: Row(
        children: List.generate(
          roles.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () => onRoleChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 6.h,
                decoration: BoxDecoration(
                  color: selectedRoleIndex == index
                      ? (isDark ? Colors.white : primaryColor)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(2.5.w),
                  boxShadow: selectedRoleIndex == index
                      ? [
                          BoxShadow(
                            color: isDark
                                ? const Color(0x1A000000)
                                : const Color(0x0A000000),
                            offset: const Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    roles[index],
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: selectedRoleIndex == index
                          ? (isDark ? const Color(0xFF111827) : Colors.white)
                          : textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}