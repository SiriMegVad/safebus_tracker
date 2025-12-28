import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Custom bus marker widget for map display
class BusMarkerWidget extends StatefulWidget {
  final bool isEmergency;
  final double rotation;
  final String busNumber;
  final bool isActive;

  const BusMarkerWidget({
    super.key,
    this.isEmergency = false,
    this.rotation = 0.0,
    required this.busNumber,
    this.isActive = true,
  });

  @override
  State<BusMarkerWidget> createState() => _BusMarkerWidgetState();
}

class _BusMarkerWidgetState extends State<BusMarkerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isEmergency) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Transform.rotate(
      angle: widget.rotation * (3.14159 / 180),
      child: widget.isEmergency
          ? AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: _buildMarkerContent(isDark),
                );
              },
            )
          : _buildMarkerContent(isDark),
    );
  }

  Widget _buildMarkerContent(bool isDark) {
    final markerColor = widget.isEmergency
        ? AppTheme.errorLight
        : widget.isActive
            ? (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
            : AppTheme.textSecondaryLight;

    return Container(
      width: 15.w,
      height: 8.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Shadow
          Positioned(
            bottom: 0,
            child: Container(
              width: 12.w,
              height: 2.h,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Main bus icon
          Container(
            width: 12.w,
            height: 6.h,
            decoration: BoxDecoration(
              color: markerColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'directions_bus',
                  color: Colors.white,
                  size: 20,
                ),
                if (widget.busNumber.isNotEmpty) ...[
                  SizedBox(height: 0.5.h),
                  Text(
                    widget.busNumber,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Direction indicator
          Positioned(
            top: 0,
            child: Container(
              width: 3.w,
              height: 1.5.h,
              decoration: BoxDecoration(
                color: markerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Emergency pulse ring
          if (widget.isEmergency)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.errorLight.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
