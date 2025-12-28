import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class LiveBusTracking extends StatefulWidget {
  final List<Map<String, dynamic>> activeBuses;

  const LiveBusTracking({
    super.key,
    required this.activeBuses,
  });

  @override
  State<LiveBusTracking> createState() => _LiveBusTrackingState();
}

class _LiveBusTrackingState extends State<LiveBusTracking> {
  int _currentBusIndex = 0;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Live Bus Tracking',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/live-map-view'),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF2563EB),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 1.w),
                      CustomIconWidget(
                        iconName: 'arrow_forward',
                        color: const Color(0xFF2563EB),
                        size: 3.w,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildMiniMap(isDark),
          SizedBox(height: 3.h),
          _buildBusCarousel(isDark),
        ],
      ),
    );
  }

  Widget _buildMiniMap(bool isDark) {
    return Container(
      height: 25.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: isDark ? const Color(0xFF4B5563) : const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Map background pattern
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2.w),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isDark ? const Color(0xFF374151) : const Color(0xFFF9FAFB),
                  isDark ? const Color(0xFF4B5563) : const Color(0xFFE5E7EB),
                ],
              ),
            ),
          ),
          // Bus markers
          ...widget.activeBuses.asMap().entries.map((entry) {
            final index = entry.key;
            final bus = entry.value;
            return Positioned(
              left: (20 + (index * 15)) % 80.w,
              top: (10 + (index * 8)) % 20.h,
              child: _buildBusMarker(bus, isDark),
            );
          }),
          // Center overlay with bus count
          Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B).withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(2.w),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? const Color(0x1A000000)
                        : const Color(0x0A000000),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'map',
                    color: const Color(0xFF2563EB),
                    size: 6.w,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '${widget.activeBuses.length} Active Buses',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isDark ? Colors.white : const Color(0xFF111827),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusMarker(Map<String, dynamic> bus, bool isDark) {
    final status = bus['status'] as String;
    Color markerColor;

    switch (status.toLowerCase()) {
      case 'on_route':
        markerColor = const Color(0xFF059669);
        break;
      case 'delayed':
        markerColor = const Color(0xFFF59E0B);
        break;
      case 'emergency':
        markerColor = const Color(0xFFDC2626);
        break;
      default:
        markerColor = const Color(0xFF6B7280);
    }

    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: markerColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: markerColor.withValues(alpha: 0.3),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Text(
        bus['busNumber'].toString(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 8.sp,
            ),
      ),
    );
  }

  Widget _buildBusCarousel(bool isDark) {
    if (widget.activeBuses.isEmpty) {
      return Container(
        height: 15.h,
        child: Center(
          child: Text(
            'No active buses',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFF9CA3AF),
                ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 15.h,
      child: PageView.builder(
        itemCount: widget.activeBuses.length,
        onPageChanged: (index) {
          setState(() {
            _currentBusIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final bus = widget.activeBuses[index];
          return _buildBusCard(bus, isDark);
        },
      ),
    );
  }

  Widget _buildBusCard(Map<String, dynamic> bus, bool isDark) {
    final status = bus['status'] as String;
    Color statusColor;

    switch (status.toLowerCase()) {
      case 'on_route':
        statusColor = const Color(0xFF059669);
        break;
      case 'delayed':
        statusColor = const Color(0xFFF59E0B);
        break;
      case 'emergency':
        statusColor = const Color(0xFFDC2626);
        break;
      default:
        statusColor = const Color(0xFF6B7280);
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF374151) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: isDark ? const Color(0xFF4B5563) : const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'directions_bus',
                    color: const Color(0xFF2563EB),
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Bus ${bus['busNumber']}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isDark ? Colors.white : const Color(0xFF111827),
                        ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(1.w),
                ),
                child: Text(
                  status.replaceAll('_', ' ').toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 8.sp,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Route: ${bus['route']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF6B7280),
                          ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Students: ${bus['studentCount']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF6B7280),
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                bus['lastUpdate'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF9CA3AF),
                      fontSize: 8.sp,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
