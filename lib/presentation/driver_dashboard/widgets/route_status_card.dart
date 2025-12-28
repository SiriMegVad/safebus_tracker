import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RouteStatusCard extends StatelessWidget {
  final String routeName;
  final int totalStudents;
  final bool isRouteActive;
  final VoidCallback onToggleRoute;

  const RouteStatusCard({
    super.key,
    required this.routeName,
    required this.totalStudents,
    required this.isRouteActive,
    required this.onToggleRoute,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x1A000000) : const Color(0x0A000000),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: isRouteActive
                      ? const Color(0xFF10B981).withValues(alpha: 0.1)
                      : const Color(0xFF6B7280).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomIconWidget(
                  iconName: 'directions_bus',
                  color: isRouteActive
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6B7280),
                  size: 6.w,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routeName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '$totalStudents students assigned',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onToggleRoute,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isRouteActive
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isRouteActive ? 'End Route' : 'Start Route',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: isRouteActive
                  ? const Color(0xFF10B981).withValues(alpha: 0.05)
                  : const Color(0xFF6B7280).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isRouteActive
                    ? const Color(0xFF10B981).withValues(alpha: 0.2)
                    : const Color(0xFF6B7280).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: isRouteActive
                      ? 'radio_button_checked'
                      : 'radio_button_unchecked',
                  color: isRouteActive
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6B7280),
                  size: 5.w,
                ),
                SizedBox(width: 2.w),
                Text(
                  isRouteActive
                      ? 'Route Active - GPS Broadcasting'
                      : 'Route Inactive',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isRouteActive
                        ? const Color(0xFF10B981)
                        : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
