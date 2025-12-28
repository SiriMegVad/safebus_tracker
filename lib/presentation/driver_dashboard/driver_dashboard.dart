import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/bottom_action_bar.dart';
import './widgets/map_view_widget.dart';
import './widgets/route_status_card.dart';
import './widgets/status_overview_cards.dart';
import './widgets/student_list_widget.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRouteActive = false;
  int _currentViewIndex = 0; // 0 = Map, 1 = Students

  // Mock data for driver dashboard
  final List<Map<String, dynamic>> _students = [
    {
      "id": 1,
      "name": "Aarav",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian boy
      "grade": "5",
      "studentId": "ST001",
      "stopName": "Kondapur, Hyderabad",
      "isPresent": true,
    },
    {
      "id": 2,
      "name": "Aadhya",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian girl
      "grade": "4",
      "studentId": "ST002",
      "stopName": "HITEC City, Hyderabad",
      "isPresent": null,
    },
    {
      "id": 3,
      "name": "Diya",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian girl
      "grade": "6",
      "studentId": "ST003",
      "stopName": "Madhapur, Hyderabad",
      "isPresent": false,
    },
    {
      "id": 4,
      "name": "Isha",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian girl
      "grade": "3",
      "studentId": "ST004",
      "stopName": "HITEC City, Hyderabad",
      "isPresent": true,
    },
    {
      "id": 5,
      "name": "Arjun",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian boy
      "grade": "5",
      "studentId": "ST005",
      "stopName": "Mehdipatnam, Hyderabad",
      "isPresent": null,
    },
    {
      "id": 6,
      "name": "Anaya",
      "photo":
          "https://cdn-icons-png.flaticon.com/512/847/847969.png", // Indian girl
      "grade": "4",
      "studentId": "ST006",
      "stopName": "Gachibowli, Hyderabad",
      "isPresent": true,
    },
  ];

  // ------------------ UPDATED: routeStops now include lat & lng ------------------
  // MapViewWidget expects each stop to have: name, status, studentCount, lat, lng
  final List<Map<String, dynamic>> _routeStops = [
    {
      "name": "HITEC City",
      "studentCount": 2,
      "status": "completed",
      "lat": 17.4435,
      "lng": 78.3772,
      "address": "HITEC City, Hyderabad"
    },
    {
      "name": "Kondapur",
      "studentCount": 1,
      "status": "current",
      "lat": 17.4691,
      "lng": 78.3629,
      "address": "Kondapur, Hyderabad"
    },
    {
      "name": "Madhapur",
      "studentCount": 1,
      "status": "upcoming",
      "lat": 17.4486,
      "lng": 78.3908,
      "address": "Madhapur, Hyderabad"
    },
    {
      "name": "Gachibowli",
      "studentCount": 1,
      "status": "upcoming",
      "lat": 17.4401,
      "lng": 78.3489,
      "address": "Gachibowli, Hyderabad"
    },
    {
      "name": "Mehdipatnam",
      "studentCount": 1,
      "status": "upcoming",
      "lat": 17.3840,
      "lng": 78.4565,
      "address": "Mehdipatnam, Hyderabad"
    },
  ];
  // -----------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentViewIndex = _tabController.index;
      });
    });

    // Keep screen awake during active routes
    if (_isRouteActive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Text(
          'Driver Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF111827),
          ),
        ),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF111827),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/notifications-center'),
            icon: Stack(
              children: [
                CustomIconWidget(
                  iconName: 'notifications_outlined',
                  color: isDark ? Colors.white : const Color(0xFF111827),
                  size: 6.w,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 3.w,
                    height: 3.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDC2626),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  // Navigate to profile
                  break;
                case 'settings':
                  // Navigate to settings
                  break;
                case 'logout':
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login-screen',
                    (route) => false,
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'person',
                      color: isDark ? Colors.white : const Color(0xFF111827),
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'settings',
                      color: isDark ? Colors.white : const Color(0xFF111827),
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'logout',
                      color: const Color(0xFFDC2626),
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Logout',
                      style: TextStyle(color: const Color(0xFFDC2626)),
                    ),
                  ],
                ),
              ),
            ],
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: isDark ? Colors.white : const Color(0xFF111827),
              size: 6.w,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Status Card
                  RouteStatusCard(
                    routeName: "Route A - Morning Pickup",
                    totalStudents: _students.length,
                    isRouteActive: _isRouteActive,
                    onToggleRoute: _toggleRoute,
                  ),

                  SizedBox(height: 4.h),

                  // Status Overview Cards
                  StatusOverviewCards(
                    activeStudents:
                        _students.where((s) => s['isPresent'] == true).length,
                    attendancePercentage: _calculateAttendancePercentage(),
                    nextStopName: _getNextStopName(),
                    nextStopETA: _getNextStopETA(),
                    nextStopStudentCount: _getNextStopStudentCount(),
                    onEmergencyCall: _handleEmergencyCall,
                  ),

                  SizedBox(height: 4.h),

                  // Tab Segments for Map/Student View
                  Container(
                    padding: EdgeInsets.all(1.w),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF374151)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _tabController.animateTo(0);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              decoration: BoxDecoration(
                                color: _currentViewIndex == 0
                                    ? (isDark
                                        ? Colors.white
                                        : const Color(0xFF2563EB))
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomIconWidget(
                                    iconName: 'map',
                                    color: _currentViewIndex == 0
                                        ? (isDark
                                            ? const Color(0xFF111827)
                                            : Colors.white)
                                        : (isDark
                                            ? const Color(0xFFCBD5E1)
                                            : const Color(0xFF6B7280)),
                                    size: 5.w,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Map View',
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: _currentViewIndex == 0
                                          ? (isDark
                                              ? const Color(0xFF111827)
                                              : Colors.white)
                                          : (isDark
                                              ? const Color(0xFFCBD5E1)
                                              : const Color(0xFF6B7280)),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _tabController.animateTo(1);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              decoration: BoxDecoration(
                                color: _currentViewIndex == 1
                                    ? (isDark
                                        ? Colors.white
                                        : const Color(0xFF2563EB))
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomIconWidget(
                                    iconName: 'people',
                                    color: _currentViewIndex == 1
                                        ? (isDark
                                            ? const Color(0xFF111827)
                                            : Colors.white)
                                        : (isDark
                                            ? const Color(0xFFCBD5E1)
                                            : const Color(0xFF6B7280)),
                                    size: 5.w,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Students',
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: _currentViewIndex == 1
                                          ? (isDark
                                              ? const Color(0xFF111827)
                                              : Colors.white)
                                          : (isDark
                                              ? const Color(0xFFCBD5E1)
                                              : const Color(0xFF6B7280)),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 3.h),

                  // Tab View Content
                  SizedBox(
                    height: 50.h,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Map View
                        MapViewWidget(
                          isRouteActive: _isRouteActive,
                          routeStops: _routeStops,
                        ),

                        // Student List View
                        StudentListWidget(
                          students: _students,
                          onAttendanceChanged: _handleAttendanceChange,
                          onMarkAllPresent: _handleMarkAllPresent,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10.h), // Space for bottom action bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: BottomActionBar(
        onMarkAllPresent: _handleMarkAllPresent,
        onEmergencyAlert: _handleEmergencyAlert,
        onEndRoute: _toggleRoute,
        isRouteActive: _isRouteActive,
      ),
    );
  }

  void _toggleRoute() {
    setState(() {
      _isRouteActive = !_isRouteActive;
    });

    HapticFeedback.mediumImpact();

    if (_isRouteActive) {
      // Start route - keep screen awake
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
      _showSuccessSnackBar('Route started - GPS broadcasting active');
    } else {
      // End route - allow screen sleep
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
          overlays: SystemUiOverlay.values);
      _showSuccessSnackBar('Route ended - Attendance records finalized');
    }
  }

  void _handleAttendanceChange(int index, bool isPresent) {
    setState(() {
      _students[index]['isPresent'] = isPresent;
    });

    final studentName = _students[index]['name'] as String;
    final status = isPresent ? 'present' : 'absent';
    _showSuccessSnackBar('$studentName marked as $status');
  }

  void _handleMarkAllPresent() {
    setState(() {
      for (var student in _students) {
        student['isPresent'] = true;
      }
    });

    HapticFeedback.mediumImpact();
    _showSuccessSnackBar('All students marked as present');
  }

  void _handleEmergencyAlert() {
    HapticFeedback.heavyImpact();
    _showSuccessSnackBar('Emergency alert sent to all contacts');
  }

  void _handleEmergencyCall() {
    // Handle emergency contact call
    _showSuccessSnackBar('Calling emergency contacts...');
  }

  double _calculateAttendancePercentage() {
    final markedStudents =
        _students.where((s) => s['isPresent'] != null).length;
    if (markedStudents == 0) return 0.0;

    final presentStudents =
        _students.where((s) => s['isPresent'] == true).length;
    return (presentStudents / markedStudents) * 100;
  }

  String _getNextStopName() {
    final nextStop = _routeStops.firstWhere(
      (stop) => stop['status'] == 'current' || stop['status'] == 'upcoming',
      orElse: () => _routeStops.last,
    );
    return nextStop['name'] as String;
  }

  String _getNextStopETA() {
    final nextStop = _routeStops.firstWhere(
      (stop) => stop['status'] == 'current' || stop['status'] == 'upcoming',
      orElse: () => _routeStops.last,
    );
    // This field used here is still 'eta' in original data – keep backward compatibility
    return (nextStop['eta'] ?? '') as String;
  }

  int _getNextStopStudentCount() {
    final nextStop = _routeStops.firstWhere(
      (stop) => stop['status'] == 'current' || stop['status'] == 'upcoming',
      orElse: () => _routeStops.last,
    );
    return nextStop['studentCount'] as int;
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
