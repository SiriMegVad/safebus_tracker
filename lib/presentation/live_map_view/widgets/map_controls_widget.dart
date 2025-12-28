import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Map controls widget for map type toggle and refresh functionality
class MapControlsWidget extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onMapTypeToggle;
  final String currentMapType;
  final bool isLoading;

  const MapControlsWidget({
    super.key,
    required this.onRefresh,
    required this.onMapTypeToggle,
    required this.currentMapType,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Positioned(
      top: 2.h,
      right: 4.w,
      child: Column(
        children: [
          // Map type toggle button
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
                onTap: onMapTypeToggle,
                borderRadius: BorderRadius.circular(8),
                child: Center(
                  child: CustomIconWidget(
                    iconName:
                        currentMapType == 'satellite' ? 'map' : 'satellite',
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 1.h),

          // Refresh button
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
                onTap: isLoading ? null : onRefresh,
                borderRadius: BorderRadius.circular(8),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                          ),
                        )
                      : CustomIconWidget(
                          iconName: 'refresh',
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                          size: 20,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
