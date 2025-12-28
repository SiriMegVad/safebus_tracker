import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Navigation controls widget for driver view
class NavigationControlsWidget extends StatelessWidget {
  final VoidCallback onStartNavigation;
  final VoidCallback onStopNavigation;
  final VoidCallback onCenterOnBus;
  final bool isNavigating;
  final bool isDriverView;

  const NavigationControlsWidget({
    super.key,
    required this.onStartNavigation,
    required this.onStopNavigation,
    required this.onCenterOnBus,
    this.isNavigating = false,
    this.isDriverView = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Positioned(
      bottom: 12.h,
      right: 4.w,
      child: Column(
        children: [
          // Center on bus button
          Container(
            width: 12.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onCenterOnBus,
                borderRadius: BorderRadius.circular(8),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'my_location',
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),

          if (isDriverView) ...[
            SizedBox(height: 1.h),

            // Navigation toggle button
            Container(
              width: 12.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: isNavigating
                    ? AppTheme.errorLight
                    : (isDark ? AppTheme.primaryDark : AppTheme.primaryLight),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: isNavigating ? onStopNavigation : onStartNavigation,
                  borderRadius: BorderRadius.circular(8),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: isNavigating ? 'stop' : 'navigation',
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
