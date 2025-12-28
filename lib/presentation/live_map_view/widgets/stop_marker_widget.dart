import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Custom stop marker widget for map display
class StopMarkerWidget extends StatelessWidget {
  final int stopNumber;
  final String status;
  final bool isChildStop;
  final bool hasStudents;

  const StopMarkerWidget({
    super.key,
    required this.stopNumber,
    required this.status,
    this.isChildStop = false,
    this.hasStudents = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 10.w,
      height: 5.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Shadow
          Positioned(
            bottom: 0,
            child: Container(
              width: 8.w,
              height: 1.h,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Main marker
          Container(
            width: 8.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              shape: BoxShape.circle,
              border: isChildStop
                  ? Border.all(
                      color:
                          isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                      width: 3,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                stopNumber.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          // Student indicator
          if (hasStudents)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 3.w,
                height: 1.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.warningLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 1,
                  ),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'person',
                    color: Colors.white,
                    size: 8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppTheme.successLight;
      case 'current':
        return AppTheme.primaryLight;
      case 'upcoming':
        return AppTheme.textSecondaryLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}
