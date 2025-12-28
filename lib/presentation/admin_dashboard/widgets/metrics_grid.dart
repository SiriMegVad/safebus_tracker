import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MetricsGrid extends StatelessWidget {
  final double onTimePerformance;
  final double attendanceRate;
  final int activeDrivers;
  final int emergencyAlerts;

  const MetricsGrid({
    super.key,
    required this.onTimePerformance,
    required this.attendanceRate,
    required this.activeDrivers,
    required this.emergencyAlerts,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 4.w,
      mainAxisSpacing: 3.h,
      childAspectRatio: 1.2,
      children: [
        _buildMetricCard(
          context,
          'On-Time Performance',
          '${onTimePerformance.toStringAsFixed(1)}%',
          'schedule',
          onTimePerformance >= 90
              ? const Color(0xFF059669)
              : const Color(0xFFF59E0B),
          isDark,
          () => _showPerformanceDetails(context),
        ),
        _buildMetricCard(
          context,
          'Student Attendance',
          '${attendanceRate.toStringAsFixed(1)}%',
          'people_alt',
          attendanceRate >= 95
              ? const Color(0xFF059669)
              : const Color(0xFFF59E0B),
          isDark,
          () => _showAttendanceDetails(context),
        ),
        _buildMetricCard(
          context,
          'Active Drivers',
          activeDrivers.toString(),
          'person',
          const Color(0xFF2563EB),
          isDark,
          () => _showDriverStatus(context),
        ),
        _buildMetricCard(
          context,
          'Emergency Alerts',
          emergencyAlerts.toString(),
          'emergency',
          emergencyAlerts > 0
              ? const Color(0xFFDC2626)
              : const Color(0xFF059669),
          isDark,
          () => _showEmergencyAlerts(context),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    String iconName,
    Color color,
    bool isDark,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: CustomIconWidget(
                    iconName: iconName,
                    color: color,
                    size: 5.w,
                  ),
                ),
                CustomIconWidget(
                  iconName: 'arrow_forward_ios',
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFF9CA3AF),
                  size: 4.w,
                ),
              ],
            ),
            SizedBox(height: 3.h),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
            ),
            SizedBox(height: 1.h),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPerformanceDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('On-Time Performance Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Current Performance: ${onTimePerformance.toStringAsFixed(1)}%'),
            const SizedBox(height: 8),
            Text('Target: 90%'),
            const SizedBox(height: 8),
            Text(onTimePerformance >= 90
                ? 'Status: Meeting Target'
                : 'Status: Below Target'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAttendanceDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Student Attendance Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Rate: ${attendanceRate.toStringAsFixed(1)}%'),
            const SizedBox(height: 8),
            Text('Target: 95%'),
            const SizedBox(height: 8),
            Text(attendanceRate >= 95
                ? 'Status: Meeting Target'
                : 'Status: Below Target'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDriverStatus(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Driver Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Drivers: $activeDrivers'),
            const SizedBox(height: 8),
            const Text('All drivers are currently on duty'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyAlerts(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Alerts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Active Alerts: $emergencyAlerts'),
            const SizedBox(height: 8),
            Text(emergencyAlerts == 0
                ? 'No active emergency alerts'
                : 'Immediate attention required'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
