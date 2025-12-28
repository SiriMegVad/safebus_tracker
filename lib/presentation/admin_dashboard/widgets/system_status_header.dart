import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class SystemStatusHeader extends StatelessWidget {
  final int activeBuses;
  final int totalStudents;
  final int alertCount;

  const SystemStatusHeader({
    super.key,
    required this.activeBuses,
    required this.totalStudents,
    required this.alertCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x1A000000) : const Color(0x0A000000),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatusItem(
              context,
              'Active Buses',
              activeBuses.toString(),
              'directions_bus',
              const Color(0xFF059669),
              isDark,
            ),
          ),
          Container(
            width: 1,
            height: 12.h,
            color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
          ),
          Expanded(
            child: _buildStatusItem(
              context,
              'Students',
              totalStudents.toString(),
              'people',
              const Color(0xFF2563EB),
              isDark,
            ),
          ),
          Container(
            width: 1,
            height: 12.h,
            color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
          ),
          Expanded(
            child: _buildStatusItem(
              context,
              'Alerts',
              alertCount.toString(),
              'warning',
              alertCount > 0
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF6B7280),
              isDark,
              showBadge: alertCount > 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
    BuildContext context,
    String label,
    String value,
    String iconName,
    Color iconColor,
    bool isDark, {
    bool showBadge = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: CustomIconWidget(
                iconName: iconName,
                color: iconColor,
                size: 6.w,
              ),
            ),
            if (showBadge)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 2.w,
                  height: 2.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDC2626),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF111827),
          ),
        ),
        SizedBox(height: 1.h),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}