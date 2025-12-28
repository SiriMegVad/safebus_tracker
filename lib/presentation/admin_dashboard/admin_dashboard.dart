import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../widgets/custom_tab_bar.dart';
import './widgets/action_buttons.dart';
import './widgets/live_bus_tracking.dart';
import './widgets/metrics_grid.dart';
import './widgets/recent_alerts_feed.dart';
import './widgets/system_status_header.dart';
import '../login_screen/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRefreshing = false;
  DateTime _lastRefresh = DateTime.now();
  int _bottomIndex = 0;

  // Mock data for buses with Hyderabad coordinates
  final List<Map<String, dynamic>> _activeBuses = [
    {
      "busNumber": 101,
      "route": "Route A - HITEC City",
      "status": "on_route",
      "studentCount": 28,
      "driverName": "Sunil Kumar",
      "lastUpdate": "2 min ago",
      "latitude": 17.4435,
      "longitude": 78.3772,
      "address": "HITEC City, Hyderabad"
    },
    {
      "busNumber": 102,
      "route": "Route B - Kondapur",
      "status": "delayed",
      "studentCount": 32,
      "driverName": "Manoj Singh",
      "lastUpdate": "5 min ago",
      "latitude": 17.4691,
      "longitude": 78.3629,
      "address": "Kondapur, Hyderabad"
    },
    {
      "busNumber": 103,
      "route": "Route C - Madhapur",
      "status": "on_route",
      "studentCount": 25,
      "driverName": "Soun kumar",
      "lastUpdate": "1 min ago",
      "latitude": 17.4486,
      "longitude": 78.3908,
      "address": "Madhapur, Hyderabad"
    },
    {
      "busNumber": 104,
      "route": "Route D - Gachibowli",
      "status": "emergency",
      "studentCount": 18,
      "driverName": "Amit Sharma",
      "lastUpdate": "Just now",
      "latitude": 17.4401,
      "longitude": 78.3489,
      "address": "Gachibowli, Hyderabad"
    },
  ];

  final List<Map<String, dynamic>> _recentAlerts = [
    {
      "id": 1,
      "title": "Bus 104 Emergency Stop",
      "description":
          "Driver reported mechanical issue on Route D. Students safe, backup bus dispatched.",
      "type": "emergency",
      "priority": "high",
      "status": "pending",
      "busNumber": 104,
      "timestamp": "2 min ago",
      "driverName": "Amit Sharma",
    },
    {
      "id": 2,
      "title": "Route B Delay",
      "description":
          "Traffic congestion causing 15-minute delay on Route B. Parents notified.",
      "type": "delay",
      "priority": "medium",
      "status": "acknowledged",
      "busNumber": 102,
      "timestamp": "8 min ago",
      "driverName": "Manoj Singh",
    },
    {
      "id": 3,
      "title": "Weather Advisory",
      "description":
          "Heavy rain expected. All drivers advised to reduce speed and increase following distance.",
      "type": "weather",
      "priority": "medium",
      "status": "resolved",
      "busNumber": 0,
      "timestamp": "25 min ago",
      "driverName": "System",
    },
    {
      "id": 4,
      "title": "Route Change Notification",
      "description":
          "Temporary route change for Bus 101 due to road construction on Main Street.",
      "type": "route_change",
      "priority": "low",
      "status": "resolved",
      "busNumber": 101,
      "timestamp": "1 hour ago",
      "driverName": "Sunil Kumar",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    // keep bottom nav synced when user taps top tabs or swipes
    _tabController.addListener(() {
      if (mounted) {
        setState(() {
          _bottomIndex = _tabController.index;
        });
      }
    });
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    // Auto-refresh every 60 seconds during school hours
    Future.delayed(const Duration(seconds: 60), () {
      if (mounted && _isSchoolHours()) {
        _refreshData();
        _startAutoRefresh();
      }
    });
  }

  bool _isSchoolHours() {
    final now = DateTime.now();
    final hour = now.hour;
    // School hours: 6 AM to 6 PM on weekdays
    return hour >= 6 && hour <= 18 && now.weekday <= 5;
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
    });

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
        _lastRefresh = DateTime.now();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CustomIconWidget(
                iconName: 'refresh',
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text('Dashboard data updated'),
            ],
          ),
          backgroundColor: const Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _logout() {
    Navigator.pop(context); // Close dialog first

    // Navigate to login screen and clear current screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );

    // Show logout message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out successfully')),
    );
  }

  // ---------------- Functionality methods ----------------

  // Show metric details bottom sheet (has Close button)
  void _showMetricDetails(String title, String value) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 2.h),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              SizedBox(height: 2.h),
              Text(
                'More details about $title are shown here.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 3.h),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Show bus details bottom sheet (has Close button)
  void _showBusDetails(Map<String, dynamic> bus) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      builder: (ctx) {
        final driverName = bus['driverName'] ?? 'Driver';
        final initials = driverName
            .split(' ')
            .where((s) => s.isNotEmpty)
            .map((s) => s[0])
            .take(2)
            .join();
        return Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(radius: 22, child: Text(initials)),
                SizedBox(width: 3.w),
                Expanded(
                    child: Text('Bus ${bus['busNumber']} - ${bus['route']}',
                        style: Theme.of(context).textTheme.titleMedium)),
              ]),
              SizedBox(height: 2.h),
              Text('Driver: ${bus['driverName']}'),
              SizedBox(height: 1.h),
              Text('Students: ${bus['studentCount']}'),
              SizedBox(height: 1.h),
              if (bus.containsKey('latitude') && bus.containsKey('longitude'))
                Text('Location: ${bus['latitude']}, ${bus['longitude']}'),
              SizedBox(height: 1.h),
              Text('Last update: ${bus['lastUpdate']}'),
              SizedBox(height: 3.h),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Show user profile dialog (top-right profile icon)
  void _showUserProfile() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Profile'),
          content: Row(
            children: [
              const CircleAvatar(radius: 26, child: Icon(Icons.person)),
              SizedBox(width: 3.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('Admin User'),
                  SizedBox(height: 4),
                  Text('admin@safebus.com', style: TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
          actions: [
            // ✅ Logout button on left
            TextButton(
              onPressed: _logout,
              child: const Text('Logout'),
            ),
            // Close button on right
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // ---------------- Build UI (layout kept same) ----------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // bottom safe padding to avoid bottom overflow (system nav + bottom bar + FAB)
    final double bottomSafe = MediaQuery.of(context).padding.bottom;
    final double bottomPad = bottomSafe + kBottomNavigationBarHeight + 3.h;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFFAFAFA),
      appBar: CustomAppBar(
        title: 'Admin Dashboard',
        showNotificationBadge: true,
        notificationCount:
            _recentAlerts.where((a) => a['status'] == 'pending').length,
        actions: [
          // user profile icon (functionality only)
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _showUserProfile,
            tooltip: 'Profile',
          ),
          // refresh icon
          IconButton(
            icon: _isRefreshing
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? Colors.white : const Color(0xFF111827),
                      ),
                    ),
                  )
                : CustomIconWidget(
                    iconName: 'refresh',
                    color: isDark ? Colors.white : const Color(0xFF111827),
                    size: 24,
                  ),
            onPressed: _isRefreshing ? null : _refreshData,
            tooltip: 'Refresh Data',
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Top Tab Bar - make scrollable and constrained to avoid overflow
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              constraints: BoxConstraints(minHeight: 6.h, maxHeight: 8.h),
              child: CustomTabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: const [
                  CustomTab(label: 'Overview', icon: Icons.dashboard),
                  CustomTab(label: 'Buses', icon: Icons.directions_bus),
                  CustomTab(label: 'Routes', icon: Icons.map),
                  CustomTab(label: 'Reports', icon: Icons.assessment),
                  CustomTab(label: 'Settings', icon: Icons.settings),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(bottomPad),
                  _buildBusesTab(bottomPad),
                  _buildRoutesTab(bottomPad),
                  _buildReportsTab(bottomPad),
                  _buildSettingsTab(bottomPad),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom navigation - taps navigate the TabController and update selected index
      bottomNavigationBar: SafeArea(
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _bottomIndex,
          onTap: (i) {
            if (mounted) {
              setState(() => _bottomIndex = i);
              _tabController.animateTo(i);
            }
          },
          selectedFontSize: 11,
          unselectedFontSize: 11,
          iconSize: 22,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard), label: 'Overview'),
            BottomNavigationBarItem(
                icon: Icon(Icons.directions_bus), label: 'Buses'),
            BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Routes'),
            BottomNavigationBarItem(
                icon: Icon(Icons.notifications), label: 'Alerts'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Admin'),
          ],
        ),
      ),

      floatingActionButton: const CustomEmergencyFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // ---------------- Tab builders ----------------

  Widget _buildOverviewTab(double bottomPad) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SystemStatusHeader(
              activeBuses: _activeBuses.length,
              totalStudents: _activeBuses.fold<int>(
                0,
                (sum, bus) => sum + (bus['studentCount'] as int),
              ),
              alertCount: _recentAlerts
                  .where((alert) => alert['status'] == 'pending')
                  .length,
            ),

            SizedBox(height: 4.h),

            // Metrics Grid - pass onMetricTap handler (functionality)
            ResponsiveMetricsGrid(
              onTimePerformance: 87.5,
              attendanceRate: 96.2,
              activeDrivers: _activeBuses.length,
              emergencyAlerts: _recentAlerts
                  .where((alert) =>
                      alert['type'] == 'emergency' &&
                      alert['status'] == 'pending')
                  .length,
              onMetricTap: (title, value) => _showMetricDetails(title, value),
            ),

            SizedBox(height: 4.h),

            // Live Bus Tracking (UI kept same)
            LiveBusTracking(
              activeBuses: _activeBuses,
            ),

            SizedBox(height: 4.h),

            // Recent Alerts Feed (UI kept)
            RecentAlertsFeed(
              alerts: _recentAlerts,
            ),

            SizedBox(height: 4.h),

            // Action Buttons
            const ActionButtons(),

            SizedBox(height: 2.h),

            // Last refresh indicator
            Center(
              child: Text(
                'Last updated: ${_formatLastRefresh()}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF9CA3AF),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusesTab(double bottomPad) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Buses (${_activeBuses.length})',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _activeBuses.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final bus = _activeBuses[index];
                // Tap shows details
                return GestureDetector(
                  onTap: () => _showBusDetails(bus),
                  child: _buildBusCard(bus),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutesTab(double bottomPad) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Route Management',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),
            Center(
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'map',
                    color: const Color(0xFF2563EB),
                    size: 15.w,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Route Management',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Manage bus routes, stops, and schedules',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF9CA3AF),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsTab(double bottomPad) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reports & Analytics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),
            Center(
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'assessment',
                    color: const Color(0xFF059669),
                    size: 15.w,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Reports & Analytics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Generate detailed reports and view analytics',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF9CA3AF),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab(double bottomPad) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'System Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 3.h),
            Center(
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'settings',
                    color: const Color(0xFF6B7280),
                    size: 15.w,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'System Settings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Configure system preferences and user management',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF9CA3AF),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Bus card (kept same logic, extra constraints to avoid overflow) ----------
  Widget _buildBusCard(Map<String, dynamic> bus) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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

    // alpha for 10%:
    final int alpha10 = (0.10 * 255).round();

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
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'directions_bus',
                    color: const Color(0xFF2563EB),
                    size: 6.w,
                  ),
                  SizedBox(width: 3.w),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 50.w),
                    child: Text(
                      'Bus ${bus['busNumber']}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(alpha10),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: Text(
                  status.replaceAll('_', ' ').toUpperCase(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Route: ${bus['route']}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF6B7280),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Driver: ${bus['driverName']}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF6B7280),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Students: ${bus['studentCount']}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 3.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 20.w),
                child: Text(
                  bus['lastUpdate'] as String,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? const Color(0xFF64748B)
                        : const Color(0xFF9CA3AF),
                  ),
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatLastRefresh() {
    final difference = DateTime.now().difference(_lastRefresh);
    if (difference.inSeconds < 60) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    return '${difference.inHours} hrs ago';
  }
}

/// Local emergency FAB so code compiles even if original widget missing.
class CustomEmergencyFAB extends StatelessWidget {
  const CustomEmergencyFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {},
      backgroundColor: const Color(0xFFD14343),
      child: const Icon(Icons.warning, color: Colors.white),
    );
  }
}

// ---------- ResponsiveMetricsGrid with tap callback ----------
class ResponsiveMetricsGrid extends StatelessWidget {
  final double onTimePerformance;
  final double attendanceRate;
  final int activeDrivers;
  final int emergencyAlerts;
  final void Function(String title, String value)? onMetricTap;

  const ResponsiveMetricsGrid({
    super.key,
    required this.onTimePerformance,
    required this.attendanceRate,
    required this.activeDrivers,
    required this.emergencyAlerts,
    this.onMetricTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final maxW = constraints.maxWidth;
      final int columns = maxW >= 600 ? 4 : 2;
      final double spacing = 4.w;
      final double cardWidth = (maxW - (columns - 1) * spacing) / columns;

      Widget card(String title, String value) {
        return SizedBox(
          width: cardWidth,
          child: GestureDetector(
            onTap: () {
              if (onMetricTap != null) onMetricTap!(title, value);
            },
            child: _MetricCard(
              title: title,
              value: value,
              iconName: title.toLowerCase(),
            ),
          ),
        );
      }

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          card('Performance', '${onTimePerformance.toStringAsFixed(1)}%'),
          card('Attendance', '${attendanceRate.toStringAsFixed(1)}%'),
          card('Active Drivers', '$activeDrivers'),
          card('Emergency Alerts', '$emergencyAlerts'),
        ],
      );
    });
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String iconName;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.iconName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // icon + chevron
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF111827)
                        : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.insert_chart_outlined,
                    size: 12.sp,
                    color: isDark ? Colors.white : const Color(0xFF2563EB),
                  ),
                ),
                Icon(Icons.chevron_right, size: 16.sp),
              ],
            ),

            SizedBox(height: 2.h),

            // value with FittedBox to avoid overflow
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 1.h),

            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color:
                    isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
