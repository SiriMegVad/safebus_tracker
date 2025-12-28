import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MapViewWidget extends StatefulWidget {
  final bool isRouteActive;
  final List<Map<String, dynamic>> routeStops;

  const MapViewWidget({
    super.key,
    required this.isRouteActive,
    required this.routeStops,
  });

  @override
  State<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends State<MapViewWidget> {
  int _selectedStopIndex = 0;
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 50.h,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // ---------- LIVE MAP INTEGRATION ----------
            // --- inside FlutterMap in view_map_widget.dart ---
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.routeStops.isNotEmpty
                    ? LatLng(
                        widget.routeStops[0]['lat'] ?? 17.3850, // Hyderabad lat
                        widget.routeStops[0]['lng'] ?? 78.4867, // Hyderabad lng
                      )
                    : LatLng(17.3850, 78.4867), // Default center: Hyderabad
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  // ✅ Fixed for Release APK
                  urlTemplate:
                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.example.safebus_tracker',
                  tileProvider:
                      NetworkTileProvider(), // Fix for release blocking issue
                ),
                MarkerLayer(
                  markers: widget.routeStops.map((stop) {
                    return Marker(
                      point: LatLng(
                        stop['lat'] ?? 17.3850,
                        stop['lng'] ?? 78.4867,
                      ),
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.location_on,
                        color: stop['status'] == 'current'
                            ? Colors.blue
                            : stop['status'] == 'completed'
                                ? Colors.green
                                : Colors.grey,
                        size: 40,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // Map controls overlay
            Positioned(
              top: 4.w,
              right: 4.w,
              child: Column(
                children: [
                  _buildMapControl(
                    context,
                    icon: 'my_location',
                    onTap: _centerOnCurrentLocation,
                    isDark: isDark,
                  ),
                  SizedBox(height: 2.w),
                  _buildMapControl(
                    context,
                    icon: 'zoom_in',
                    onTap: _zoomIn,
                    isDark: isDark,
                  ),
                  SizedBox(height: 2.w),
                  _buildMapControl(
                    context,
                    icon: 'zoom_out',
                    onTap: _zoomOut,
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // Route stops list overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 15.h,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? const Color(0x1A000000)
                          : const Color(0x0A000000),
                      offset: const Offset(0, -2),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 10.w,
                      height: 1.h,
                      margin: EdgeInsets.symmetric(vertical: 1.h),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF64748B)
                            : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        itemCount: widget.routeStops.length,
                        itemBuilder: (context, index) {
                          final stop = widget.routeStops[index];
                          final isSelected = index == _selectedStopIndex;

                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedStopIndex = index);
                              _mapController.move(
                                LatLng(stop['lat'] ?? 37.7749,
                                    stop['lng'] ?? -122.4194),
                                15,
                              );
                            },
                            child: Container(
                              width: 35.w,
                              margin: EdgeInsets.only(right: 3.w),
                              padding: EdgeInsets.all(3.w),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                        .withValues(alpha: 0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: isSelected
                                    ? Border.all(
                                        color: const Color(0xFF2563EB),
                                        width: 1)
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 6.w,
                                        height: 6.w,
                                        decoration: BoxDecoration(
                                          color: _getStopStatusColor(
                                              stop['status'] as String),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${index + 1}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Text(
                                          stop['name'] as String,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF111827),
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    '${stop['studentCount']} students',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControl(
    BuildContext context, {
    required String icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x1A000000) : const Color(0x0A000000),
              offset: const Offset(0, 2),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
        ),
        child: CustomIconWidget(
          iconName: icon,
          color: isDark ? Colors.white : const Color(0xFF111827),
          size: 5.w,
        ),
      ),
    );
  }

  Color _getStopStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'current':
        return const Color(0xFF2563EB);
      case 'upcoming':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }

  void _centerOnCurrentLocation() {
    if (widget.routeStops.isNotEmpty) {
      final stop = widget.routeStops[_selectedStopIndex];
      _mapController.move(
        LatLng(stop['lat'] ?? 37.7749, stop['lng'] ?? -122.4194),
        15,
      );
    }
  }

  void _zoomIn() {
    _mapController.move(
        _mapController.camera.center, _mapController.camera.zoom + 1);
  }

  void _zoomOut() {
    _mapController.move(
        _mapController.camera.center, _mapController.camera.zoom - 1);
  }
}
