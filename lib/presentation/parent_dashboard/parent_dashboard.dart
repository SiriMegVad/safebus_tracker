import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/mini_map_widget.dart';
import './widgets/notification_feed_widget.dart';
import './widgets/quick_actions_widget.dart';
import './widgets/status_card_widget.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRefreshing = false;
  DateTime _lastRefresh = DateTime.now();

  // Mock data for parent dashboard
  final Map<String, dynamic> _childData = {
    "childName": "Aarav",
    "grade": "5th Grade",
    "studentId": "ST2024001",
    "parentName": "Neha",
  };

  final Map<String, dynamic> _busData = {
    "busNumber": "101",
    "driverName": "Rajesh Kumar",
    "status": "On Route",
    "estimatedArrival": "8:15 AM",
    "currentLocation": "HITEC City, Hyderabad",
    "nextStop": "Kondapur, Hyderabad",
    "studentsOnBoard": 28,
    "capacity": 35,
  };

  // Updated bus location for Hyderabad
  final Map<String, dynamic> _busLocation = {
    "latitude": 17.4435, // HITEC City
    "longitude": 78.3772,
    "routeName": "Route A - Elementary",
    "direction": "To School",
    "speed": 25.5,
    "lastUpdate": "2025-08-15T07:18:30Z",
    "address": "HITEC City, Hyderabad"
  };

  final List<Map<String, dynamic>> _notifications = [
    {
      "id": 1,
      "title": "Bus Approaching",
      "message": "Bus 101 will arrive at Banjara Hills Stop in 5 minutes",
      "timestamp": "2 minutes ago",
      "priority": "medium",
      "isRead": false,
      "type": "arrival",
    },
    {
      "id": 2,
      "title": "Route Update",
      "message":
          "Slight delay due to traffic near HITEC City. New ETA: 8:20 AM",
      "timestamp": "15 minutes ago",
      "priority": "normal",
      "isRead": false,
      "type": "delay",
    },
    {
      "id": 3,
      "title": "Pickup Completed",
      "message":
          "Aarav has been picked up successfully at 7:32 AM from Kondapur, Hyderabad",
      "timestamp": "45 minutes ago",
      "priority": "normal",
      "isRead": true,
      "type": "pickup",
    },
    {
      "id": 4,
      "title": "Driver Change Notice",
      "message": "Regular driver Sumit is back. Rajesh Kumar was substitute.",
      "timestamp": "1 day ago",
      "priority": "normal",
      "isRead": true,
      "type": "info",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    // Auto-refresh every 30 seconds during active routes
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && _busData['status'] == 'On Route') {
        _refreshData();
        _startAutoRefresh();
      }
    });
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
        _lastRefresh = DateTime.now();
      });

      // Show haptic feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CustomIconWidget(
                iconName: 'refresh',
                color: Colors.white,
                size: 16,
              ),
              SizedBox(width: 2.w),
              const Text('Location updated'),
            ],
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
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
          'SafeBus Tracker',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'notifications_outlined',
                  color: isDark ? Colors.white : const Color(0xFF111827),
                  size: 24,
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, '/notifications-center'),
              ),
              if (_notifications.any((n) => !(n['isRead'] as bool)))
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'menu',
              color: isDark ? Colors.white : const Color(0xFF111827),
              size: 24,
            ),
            onPressed: () => _showMenuBottomSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor:
              isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
          unselectedLabelColor:
              isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280),
          indicatorColor:
              isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
          tabs: const [
            Tab(text: 'Home'),
            Tab(text: 'Notifications'),
            Tab(text: 'Profile'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHomeTab(),
          _buildNotificationsTab(),
          _buildProfileTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEmergencyDialog(context),
        backgroundColor: const Color(0xFFDC2626),
        foregroundColor: Colors.white,
        child: CustomIconWidget(
          iconName: 'emergency',
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good Morning, ${(_childData['parentName'] as String).split(' ').first}!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '${_childData['childName']} is on ${_busData['busNumber']}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF6B7280),
                        ),
                  ),
                ],
              ),
            ),

            // Status Card
            StatusCardWidget(
              busData: _busData,
              onTap: () => _showBusDetailsBottomSheet(context),
            ),

            // Mini Map
            MiniMapWidget(
              busLocation: _busLocation,
              onTap: () => Navigator.pushNamed(context, '/live-map-view'),
            ),

            // Quick Actions
            QuickActionsWidget(
              onCallDriver: () => _showCallDriverDialog(context),
              onEmergencyAlert: () => _showEmergencyDialog(context),
              onViewSchedule: () => _showScheduleBottomSheet(context),
            ),

            // Notification Feed
            NotificationFeedWidget(
              notifications: _notifications,
              onNotificationTap: (index) => _handleNotificationTap(index),
              onMarkAsRead: (index) => _markNotificationAsRead(index),
            ),

            SizedBox(height: 10.h), // Bottom padding for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return ListView.builder(
      padding: EdgeInsets.all(4.w),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        return _buildFullNotificationItem(notification, index);
      },
    );
  }

  Widget _buildProfileTab() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x1A000000)
                      : const Color(0x0A000000),
                  offset: const Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 15.w,
                  backgroundColor: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                  child: Text(
                    (_childData['childName'] as String)
                        .split(' ')
                        .map((n) => n[0])
                        .join(),
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  _childData['childName'] as String,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  '${_childData['grade']} • ID: ${_childData['studentId']}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Profile Options
          _buildProfileOption('Account Settings', 'manage_accounts', () {}),
          _buildProfileOption('Emergency Contacts', 'emergency', () {}),
          _buildProfileOption('Notification Settings', 'notifications', () {}),
          _buildProfileOption('Privacy & Security', 'security', () {}),
          _buildProfileOption('Help & Support', 'help', () {}),
          _buildProfileOption(
              'Sign Out', 'logout', () => _showSignOutDialog(context),
              isDestructive: true),
        ],
      ),
    );
  }

  Widget _buildFullNotificationItem(
      Map<String, dynamic> notification, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool isRead = notification['isRead'] as bool;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: !isRead
            ? Border.all(
                color:
                    isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
                width: 1,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x1A000000) : const Color(0x0A000000),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  notification['title'] as String,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ),
              if (!isRead)
                Container(
                  width: 3.w,
                  height: 3.w,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF3B82F6)
                        : const Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            notification['message'] as String,
            style: theme.textTheme.bodyMedium,
          ),
          SizedBox(height: 1.h),
          Text(
            notification['timestamp'] as String,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(String title, String icon, VoidCallback onTap,
      {bool isDestructive = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: ListTile(
        leading: CustomIconWidget(
          iconName: icon,
          color: isDestructive
              ? const Color(0xFFDC2626)
              : isDark
                  ? const Color(0xFFCBD5E1)
                  : const Color(0xFF6B7280),
          size: 24,
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isDestructive ? const Color(0xFFDC2626) : null,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'arrow_forward_ios',
          color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
          size: 16,
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      ),
    );
  }

  void _handleNotificationTap(int index) {
    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  void _markNotificationAsRead(int index) {
    setState(() {
      _notifications[index]['isRead'] = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification marked as read'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showBusDetailsBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 60.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                'Bus ${_busData['busNumber']} Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 32),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                children: [
                  _buildDetailItem(
                      'Driver', _busData['driverName'] as String, 'person'),
                  _buildDetailItem('Current Location',
                      _busData['currentLocation'] as String, 'location_on'),
                  _buildDetailItem(
                      'Next Stop', _busData['nextStop'] as String, 'stop'),
                  _buildDetailItem(
                      'Students on Board',
                      '${_busData['studentsOnBoard']}/${_busData['capacity']}',
                      'people'),
                  _buildDetailItem(
                      'Last Updated', _formatLastUpdate(), 'update'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, String icon) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: icon,
            color: isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatLastUpdate() {
    final now = DateTime.now();
    final difference = now.difference(_lastRefresh);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return '${difference.inHours} hours ago';
    }
  }

  void _showCallDriverDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'phone',
              color: const Color(0xFF059669),
              size: 24,
            ),
            SizedBox(width: 2.w),
            const Text('Call Driver'),
          ],
        ),
        content: Text('Would you like to call ${_busData['driverName']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Calling driver...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'warning',
              color: const Color(0xFFDC2626),
              size: 24,
            ),
            SizedBox(width: 2.w),
            const Text('Emergency Alert'),
          ],
        ),
        content: const Text(
          'Are you sure you want to send an emergency alert? This will notify school administrators and emergency contacts immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'check_circle',
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 2.w),
                      const Text('Emergency alert sent successfully'),
                    ],
                  ),
                  backgroundColor: const Color(0xFF10B981),
                  duration: const Duration(seconds: 4),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );
  }

  void _showScheduleBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'schedule',
                    color: isDark
                        ? const Color(0xFF3B82F6)
                        : const Color(0xFF2563EB),
                    size: 24,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Bus Schedule',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 32),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                children: [
                  _buildScheduleItem(
                      'Morning Pickup', '7:30 AM', 'Main Street Stop'),
                  _buildScheduleItem(
                      'School Arrival', '8:15 AM', 'Lincoln Elementary'),
                  _buildScheduleItem(
                      'Afternoon Pickup', '3:00 PM', 'Lincoln Elementary'),
                  _buildScheduleItem(
                      'Home Drop-off', '3:45 PM', 'Main Street Stop'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem(String title, String time, String location) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'access_time',
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  location,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }

  void _showMenuBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.w,
                height: 0.5.h,
                margin: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Text(
                  'Quick Navigation',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(height: 1),
              _buildMenuTile('Driver Dashboard', 'directions_bus_outlined', () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/driver-dashboard');
              }),
              _buildMenuTile('Live Map View', 'map_outlined', () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/live-map-view');
              }),
              _buildMenuTile('Admin Dashboard', 'admin_panel_settings_outlined',
                  () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/admin-dashboard');
              }),
              _buildMenuTile('Sign Out', 'logout_outlined', () {
                Navigator.pop(context);
                _showSignOutDialog(context);
              }, isDestructive: true),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(String title, String icon, VoidCallback onTap,
      {bool isDestructive = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: CustomIconWidget(
        iconName: icon,
        color: isDestructive
            ? const Color(0xFFDC2626)
            : isDark
                ? const Color(0xFFCBD5E1)
                : const Color(0xFF6B7280),
        size: 24,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDestructive ? const Color(0xFFDC2626) : null,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login-screen',
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
