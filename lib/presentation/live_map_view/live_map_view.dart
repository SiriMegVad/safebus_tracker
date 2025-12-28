import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

// map packages
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/battery_warning_widget.dart';
import './widgets/bus_marker_widget.dart';
import './widgets/map_controls_widget.dart';
import './widgets/navigation_controls_widget.dart';
import './widgets/route_bottom_sheet_widget.dart';
import './widgets/stop_marker_widget.dart';

class LiveMapView extends StatefulWidget {
  @override
  State<LiveMapView> createState() => _LiveMapViewState();
}

class _LiveMapViewState extends State<LiveMapView>
    with TickerProviderStateMixin {
  Timer? _locationUpdateTimer;
  String _currentMapType = 'standard';
  bool _isLoading = false;
  bool _isNavigating = false;
  bool _showBatteryWarning = true;
  bool _isDriverView = false;
  bool _isEmergencyMode = false;

  // Map controller & zoom
  final MapController _mapController = MapController();
  double _currentZoom = 15.0;

  // Mock data for bus tracking
  final Map<String, dynamic> _busData = {
    "busNumber": "101",
    "routeName": "Route A - Morning",
    "currentStop": "HITEC City",
    "nextStop": "Kondapur",
    "estimatedTime": "3 min",
    "delayStatus": "On Time",
    "latitude": 17.4435, // HITEC City
    "longitude": 78.3772,
    "heading": 45.0,
    "speed": 25.5,
    "lastUpdate": DateTime.now(),
  };

  final List<Map<String, dynamic>> _routeStops = [
    {
      "id": 1,
      "name": "HITEC City",
      "address": "HITEC City, Hyderabad, Lat: 17.4435, Lng: 78.3772",
      "latitude": 17.4435,
      "longitude": 78.3772,
      "status": "completed",
      "estimatedTime": "Departed",
      "isChildStop": false,
      "hasStudents": true,
      "studentsCount": 15,
    },
    {
      "id": 2,
      "name": "Kondapur",
      "address": "Kondapur, Hyderabad, Lat: 17.4691, Lng: 78.3629",
      "latitude": 17.4691,
      "longitude": 78.3629,
      "status": "current",
      "estimatedTime": "3 min",
      "isChildStop": true,
      "hasStudents": true,
      "studentsCount": 3,
    },
    {
      "id": 3,
      "name": "Madhapur",
      "address": "Madhapur, Hyderabad, Lat: 17.4486, Lng: 78.3908",
      "latitude": 17.4486,
      "longitude": 78.3908,
      "status": "upcoming",
      "estimatedTime": "8 min",
      "isChildStop": false,
      "hasStudents": true,
      "studentsCount": 7,
    },
    {
      "id": 4,
      "name": "Gachibowli",
      "address": "Gachibowli, Hyderabad, Lat: 17.4401, Lng: 78.3489",
      "latitude": 17.4401,
      "longitude": 78.3489,
      "status": "upcoming",
      "estimatedTime": "15 min",
      "isChildStop": false,
      "hasStudents": false,
      "studentsCount": 0,
    },
    {
      "id": 5,
      "name": "Mehdipatnam",
      "address": "Mehdipatnam, Hyderabad, Lat: 17.3840, Lng: 78.4565",
      "latitude": 17.3840,
      "longitude": 78.4565,
      "status": "upcoming",
      "estimatedTime": "22 min",
      "isChildStop": false,
      "hasStudents": true,
      "studentsCount": 5,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeMapView();
    _startLocationUpdates();
    _checkUserRole();
  }

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    super.dispose();
  }

  void _initializeMapView() {
    setState(() => _isLoading = true);

    // small delay to simulate map init
    Future.delayed(Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isLoading = false);
        // ensure map centers on bus after build
        Future.delayed(Duration(milliseconds: 200), () {
          _centerOnBus();
        });
      }
    });
  }

  void _checkUserRole() {
    final userRole = "parent"; // "parent", "driver", "admin"
    setState(() {
      _isDriverView = userRole == "driver";
    });
  }

  void _startLocationUpdates() {
    _locationUpdateTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      if (mounted) _updateBusLocation();
    });
  }

  void _updateBusLocation() {
    // Simulate real-time location updates
    setState(() {
      _busData["lastUpdate"] = DateTime.now();
      _busData["latitude"] = (_busData["latitude"] as double) + 0.0001;
      _busData["longitude"] = (_busData["longitude"] as double) + 0.0001;
    });

    // Move map center to new location if controller is ready
    try {
      _mapController.move(
        LatLng(_busData["latitude"] as double, _busData["longitude"] as double),
        _currentZoom,
      );
    } catch (_) {
      // controller may not be attached yet — ignore
    }
  }

  void _refreshMap() {
    setState(() => _isLoading = true);

    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        _updateBusLocation();
        setState(() => _isLoading = false);
      }
    });
  }

  void _toggleMapType() {
    setState(() {
      _currentMapType =
          _currentMapType == 'standard' ? 'satellite' : 'standard';
    });
  }

  void _centerOnBus() {
    final lat = _busData["latitude"] as double;
    final lng = _busData["longitude"] as double;
    try {
      _mapController.move(LatLng(lat, lng), _currentZoom);
    } catch (_) {
      Future.delayed(Duration(milliseconds: 300), () {
        try {
          _mapController.move(LatLng(lat, lng), _currentZoom);
        } catch (_) {}
      });
    }
  }

  void _startNavigation() {
    setState(() => _isNavigating = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
                iconName: 'navigation', color: Colors.white, size: 20),
            SizedBox(width: 2.w),
            Text('Turn-by-turn navigation started'),
          ],
        ),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _stopNavigation() {
    setState(() => _isNavigating = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(iconName: 'stop', color: Colors.white, size: 20),
            SizedBox(width: 2.w),
            Text('Navigation stopped'),
          ],
        ),
        backgroundColor: AppTheme.errorLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _onStopTap(Map<String, dynamic> stop) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildStopDetailsSheet(stop),
    );
  }

  Widget _buildStopDetailsSheet(Map<String, dynamic> stop) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 10.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 1.h),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12.w,
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: _getStopStatusColor(stop["status"]),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${stop["id"]}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stop["name"],
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.textPrimaryDark
                                    : AppTheme.textPrimaryLight,
                              ),
                            ),
                            Text(
                              stop["address"],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  _buildDetailRow(
                      'Status', _getStatusDisplayText(stop["status"]), isDark),
                  _buildDetailRow(
                      'Estimated Time', stop["estimatedTime"], isDark),
                  _buildDetailRow(
                      'Students', '${stop["studentsCount"]} students', isDark),
                  if (stop["isChildStop"] == true) ...[
                    SizedBox(height: 2.h),
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'child_care',
                            color: isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                            size: 24,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Child\'s Stop',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: isDark
                                        ? AppTheme.primaryDark
                                        : AppTheme.primaryLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'You will receive notifications for this stop',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Close')),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _centerOnBus();
                            },
                            child: Text('View on Map')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStopStatusColor(String status) {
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

  String _getStatusDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Completed';
      case 'current':
        return 'Current Stop';
      case 'upcoming':
        return 'Upcoming';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Choose tile server by map type
    final String tileUrl = _currentMapType == 'satellite'
        ? 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png'
        : 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Live Map View',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
        actions: [
          if (_isDriverView)
            IconButton(
              onPressed: () {
                setState(() => _isEmergencyMode = !_isEmergencyMode);
              },
              icon: CustomIconWidget(
                iconName: _isEmergencyMode ? 'emergency' : 'emergency_outlined',
                color: _isEmergencyMode
                    ? AppTheme.errorLight
                    : (isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight),
                size: 24,
              ),
              tooltip: 'Emergency Mode',
            ),
        ],
      ),
      body: Stack(
        children: [
          // == FlutterMap ==
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              // do not set center/zoom here to avoid named param mismatch for your flutter_map version
              maxZoom: 18.0,
              minZoom: 3.0,
              onTap: (tapPos, point) {
                // optionally handle taps
              },
            ),
            children: [
              TileLayer(
                urlTemplate: tileUrl,
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.safebus_tracker',
              ),

              // Marker layer: bus + stops
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(_busData["latitude"] as double,
                        _busData["longitude"] as double),
                    width: 56,
                    height: 56,
                    // your flutter_map wants `child` (not builder)
                    child: GestureDetector(
                      onTap: () {
                        _showBusDetails(_busData);
                      },
                      child: BusMarkerWidget(
                        busNumber: _busData["busNumber"],
                        rotation: (_busData["heading"] as double),
                        isEmergency: _isEmergencyMode,
                        isActive: true,
                      ),
                    ),
                  ),

                  // stops
                  ..._routeStops.map((stop) {
                    return Marker(
                      point: LatLng(stop["latitude"] as double,
                          stop["longitude"] as double),
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        onTap: () => _onStopTap(stop),
                        child: StopMarkerWidget(
                          stopNumber: stop["id"],
                          status: stop["status"],
                          isChildStop: stop["isChildStop"] ?? false,
                          hasStudents: stop["hasStudents"] ?? false,
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ],
          ),

          // Map controls (top-right)
          MapControlsWidget(
            onRefresh: _refreshMap,
            onMapTypeToggle: _toggleMapType,
            currentMapType: _currentMapType,
            isLoading: _isLoading,
          ),

          // Navigation controls (bottom-right)
          NavigationControlsWidget(
            onStartNavigation: _startNavigation,
            onStopNavigation: _stopNavigation,
            onCenterOnBus: _centerOnBus,
            isNavigating: _isNavigating,
            isDriverView: _isDriverView,
          ),

          // Battery warning (top area)
          BatteryWarningWidget(
            onDismiss: () {
              setState(() {
                _showBatteryWarning = false;
              });
            },
            isVisible: _showBatteryWarning,
          ),

          // Route bottom sheet
          RouteBottomSheetWidget(
            routeData: _busData,
            stops: _routeStops,
            onStopTap: _onStopTap,
            isDriverView: _isDriverView,
          ),
        ],
      ),
    );
  }

  // small bus detail sheet used by marker tap
  void _showBusDetails(Map<String, dynamic> bus) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Bus ${bus['busNumber']}',
                  style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 1.h),
              Text(bus['routeName'] ?? ''),
              SizedBox(height: 2.h),
              Text('Location: ${bus['latitude']}, ${bus['longitude']}'),
              SizedBox(height: 2.h),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx), child: Text('Close')),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }
}
