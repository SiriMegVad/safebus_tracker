import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/notification_card_widget.dart';
import './widgets/notification_filter_chips_widget.dart';
import './widgets/notification_search_bar_widget.dart';
import './widgets/notification_settings_widget.dart';

class NotificationsCenter extends StatefulWidget {
  const NotificationsCenter({super.key});

  @override
  State<NotificationsCenter> createState() => _NotificationsCenterState();
}

class _NotificationsCenterState extends State<NotificationsCenter>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _filterScrollController = ScrollController();

  // State variables
  String _selectedFilter = "All";
  String _searchQuery = "";
  bool _isSearchExpanded = false;
  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;

  // Filter options
  final List<String> _filterOptions = [
    "All",
    "Emergency",
    "Delays",
    "Arrivals",
    "Route_Changes",
    "Departures"
  ];

  // Mock notifications data (Hyderabad-based)
  final List<Map<String, dynamic>> _allNotifications = [
    {
      "id": 1,
      "title": "Emergency Alert",
      "message":
          "Bus 42 broke down near Gachibowli. A backup bus is on the way. Please wait for further updates.",
      "type": "emergency",
      "priority": "emergency",
      "busNumber": "42",
      "routeName": "Gachibowli - HITEC City Route",
      "timestamp": DateTime.now().subtract(Duration(minutes: 5)),
      "isRead": false,
      "hasLocation": true,
      "actionRequired": true,
    },
    {
      "id": 2,
      "title": "Bus Approaching",
      "message":
          "Bus 15 is approaching Kondapur stop. Estimated arrival: 3 minutes.",
      "type": "arrival",
      "priority": "important",
      "busNumber": "15",
      "routeName": "Kondapur - HITEC City Route",
      "timestamp": DateTime.now().subtract(Duration(minutes: 8)),
      "isRead": false,
      "hasLocation": true,
      "actionRequired": false,
    },
    {
      "id": 3,
      "title": "Route Change Notice",
      "message":
          "Due to road work at Madhapur, Bus 101 will take an alternate route. Expected delay: 10-15 minutes.",
      "type": "route_change",
      "priority": "important",
      "busNumber": "101",
      "routeName": "Madhapur - School Route",
      "timestamp": DateTime.now().subtract(Duration(minutes: 15)),
      "isRead": true,
      "hasLocation": false,
      "actionRequired": false,
    },
    {
      "id": 4,
      "title": "Departure Notification",
      "message":
          "Bus 103 has left Delhi Public School, Gachibowli. ETA at your stop: 4:25 PM.",
      "type": "departure",
      "priority": "standard",
      "busNumber": "103",
      "routeName": "School - Mehdipatnam Route",
      "timestamp": DateTime.now().subtract(Duration(minutes: 22)),
      "isRead": true,
      "hasLocation": true,
      "actionRequired": false,
    },
    {
      "id": 5,
      "title": "Traffic Delay",
      "message":
          "Bus 104 delayed due to heavy traffic at Jubilee Hills. Current delay: 8 minutes.",
      "type": "delay",
      "priority": "important",
      "busNumber": "104",
      "routeName": "Jubilee Hills - School Route",
      "timestamp": DateTime.now().subtract(Duration(minutes: 35)),
      "isRead": false,
      "hasLocation": true,
      "actionRequired": false,
    },
    {
      "id": 6,
      "title": "Bus Arrived",
      "message":
          "Bus 12 reached Chirec International School, Gachibowli. All students dropped safely.",
      "type": "arrival",
      "priority": "standard",
      "busNumber": "12",
      "routeName": "Gachibowli - School Route",
      "timestamp": DateTime.now().subtract(Duration(hours: 1, minutes: 10)),
      "isRead": true,
      "hasLocation": true,
      "actionRequired": false,
    },
    {
      "id": 7,
      "title": "Weather Advisory",
      "message":
          "Heavy rain in Hyderabad may cause slight delays. Please allow extra time for pickups.",
      "type": "delay",
      "priority": "important",
      "busNumber": "",
      "routeName": "All Hyderabad Routes",
      "timestamp": DateTime.now().subtract(Duration(hours: 2)),
      "isRead": true,
      "hasLocation": false,
      "actionRequired": false,
    },
    {
      "id": 8,
      "title": "Driver Update",
      "message":
          "Your regular driver, Mr. Ramesh, will be back tomorrow. Today's driver is Mr. Suresh.",
      "type": "route_change",
      "priority": "standard",
      "busNumber": "15",
      "routeName": "Kondapur - HITEC City Route",
      "timestamp": DateTime.now().subtract(Duration(hours: 3)),
      "isRead": false,
      "hasLocation": false,
      "actionRequired": false,
    },
    {
      "id": 9,
      "title": "Schedule Change",
      "message":
          "Tomorrow's pickup time is 10 minutes earlier due to a school event. New time: 7:45 AM.",
      "type": "route_change",
      "priority": "important",
      "busNumber": "8",
      "routeName": "Mehdipatnam - School Route",
      "timestamp": DateTime.now().subtract(Duration(hours: 5)),
      "isRead": true,
      "hasLocation": false,
      "actionRequired": true,
    },
    {
      "id": 10,
      "title": "Maintenance Complete",
      "message":
          "Bus 42 repair is done. Service will be normal from tomorrow morning.",
      "type": "departure",
      "priority": "standard",
      "busNumber": "42",
      "routeName": "Gachibowli - HITEC City Route",
      "timestamp": DateTime.now().subtract(Duration(days: 1)),
      "isRead": true,
      "hasLocation": false,
      "actionRequired": false,
    },
  ];

  List<Map<String, dynamic>> _filteredNotifications = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _scrollController.addListener(_onScroll);
    _filteredNotifications = List.from(_allNotifications);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _filterScrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMoreData) {
        _loadMoreNotifications();
      }
    }
  }

  void _loadMoreNotifications() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate loading more data
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _currentPage++;
          // Simulate no more data after page 3
          if (_currentPage > 3) {
            _hasMoreData = false;
          }
        });
      }
    });
  }

  void _filterNotifications() {
    setState(() {
      _filteredNotifications = _allNotifications.where((notification) {
        // Apply search filter
        bool matchesSearch = _searchQuery.isEmpty ||
            (notification["message"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (notification["busNumber"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (notification["routeName"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (notification["type"] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());

        // Apply category filter
        bool matchesFilter = _selectedFilter == "All" ||
            (notification["type"] as String)
                .toLowerCase()
                .contains(_selectedFilter.toLowerCase().replaceAll('_', ''));

        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _onFilterSelected(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _filterNotifications();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterNotifications();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate refresh
    await Future.delayed(Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isLoading = false;
        _currentPage = 1;
        _hasMoreData = true;
        _filteredNotifications = List.from(_allNotifications);
      });
    }
  }

  void _markNotificationAsRead(int notificationId) {
    setState(() {
      final index =
          _allNotifications.indexWhere((n) => n["id"] == notificationId);
      if (index != -1) {
        _allNotifications[index]["isRead"] = true;
      }
    });
    _filterNotifications();
  }

  void _deleteNotification(int notificationId) {
    setState(() {
      _allNotifications.removeWhere((n) => n["id"] == notificationId);
    });
    _filterNotifications();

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
            Text('Notification deleted'),
          ],
        ),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            // Implement undo functionality
          },
        ),
      ),
    );
  }

  void _shareNotification(Map<String, dynamic> notification) {
    final message = "${notification["title"]}\n${notification["message"]}";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notification shared: ${notification["title"]}'),
        backgroundColor: AppTheme.primaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _contactDriver(Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'phone',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Contact Driver'),
          ],
        ),
        content: Text(
            'Would you like to contact the driver for Bus ${notification["busNumber"]}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Calling driver for Bus ${notification["busNumber"]}...'),
                  backgroundColor: AppTheme.primaryLight,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            child: Text('Call'),
          ),
        ],
      ),
    );
  }

  void _showNotificationDetails(Map<String, dynamic> notification) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildNotificationDetailsSheet(notification),
    );
  }

  void _showNotificationSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => NotificationSettingsWidget(
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: theme.textTheme.headlineSmall?.copyWith(
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showNotificationSettings,
            icon: CustomIconWidget(
              iconName: 'settings',
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
              size: 24,
            ),
            tooltip: 'Notification Settings',
          ),
          SizedBox(width: 2.w),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'inbox',
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text('All'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'mark_email_unread',
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text('Unread'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'archive',
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text('Archive'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          NotificationSearchBarWidget(
            initialQuery: _searchQuery,
            onSearchChanged: _onSearchChanged,
            onClearSearch: () {
              setState(() {
                _searchQuery = "";
              });
              _filterNotifications();
            },
            isExpanded: _isSearchExpanded,
            onToggleExpanded: () {
              setState(() {
                _isSearchExpanded = !_isSearchExpanded;
              });
            },
          ),

          // Filter chips
          NotificationFilterChipsWidget(
            filters: _filterOptions,
            selectedFilter: _selectedFilter,
            onFilterSelected: _onFilterSelected,
            scrollController: _filterScrollController,
          ),

          SizedBox(height: 1.h),

          // Notifications list
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildNotificationsList(_filteredNotifications),
                _buildNotificationsList(_filteredNotifications
                    .where((n) => !(n["isRead"] as bool))
                    .toList()),
                _buildNotificationsList(_filteredNotifications
                    .where((n) => (n["isRead"] as bool))
                    .toList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(List<Map<String, dynamic>> notifications) {
    if (notifications.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppTheme.primaryLight,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.only(bottom: 10.h),
        itemCount: notifications.length + (_isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= notifications.length) {
            return _buildLoadingIndicator();
          }

          final notification = notifications[index];
          return NotificationCardWidget(
            notification: notification,
            onTap: () => _showNotificationDetails(notification),
            onMarkRead: () => _markNotificationAsRead(notification["id"]),
            onShare: () => _shareNotification(notification),
            onContactDriver: () => _contactDriver(notification),
            onDelete: () => _deleteNotification(notification["id"]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'notifications_none',
            color:
                isDark ? AppTheme.textDisabledDark : AppTheme.textDisabledLight,
            size: 64,
          ),
          SizedBox(height: 2.h),
          Text(
            'No notifications found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try adjusting your search terms'
                : 'You\'re all caught up!',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppTheme.textDisabledDark
                  : AppTheme.textDisabledLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryLight,
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildNotificationDetailsSheet(Map<String, dynamic> notification) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priority =
        (notification["priority"] as String? ?? "standard").toLowerCase();
    final timestamp = notification["timestamp"] as DateTime? ?? DateTime.now();

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar and header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Column(
              children: [
                Container(
                  width: 10.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 4.w,
                      decoration: BoxDecoration(
                        color: _getPriorityColor(priority),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        notification["title"] as String? ?? "",
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: CustomIconWidget(
                        iconName: 'close',
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bus and route info
                  if ((notification["busNumber"] as String? ?? "").isNotEmpty ||
                      (notification["routeName"] as String? ?? "").isNotEmpty)
                    Container(
                      padding: EdgeInsets.all(4.w),
                      margin: EdgeInsets.only(bottom: 2.h),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.surfaceDark
                            : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.borderDark
                              : AppTheme.borderLight,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'directions_bus',
                            color: AppTheme.primaryLight,
                            size: 24,
                          ),
                          SizedBox(width: 3.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((notification["busNumber"] as String? ?? "")
                                  .isNotEmpty)
                                Text(
                                  'Bus ${notification["busNumber"]}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isDark
                                        ? AppTheme.textPrimaryDark
                                        : AppTheme.textPrimaryLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if ((notification["routeName"] as String? ?? "")
                                  .isNotEmpty)
                                Text(
                                  notification["routeName"] as String,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Message content
                  Text(
                    'Message',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    notification["message"] as String? ?? "",
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: 3.h),

                  // Timestamp and details
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.borderDark : AppTheme.borderLight,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'access_time',
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                              size: 20,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              'Received',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                            ),
                            Spacer(),
                            Text(
                              _formatDetailedTimestamp(timestamp),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? AppTheme.textPrimaryDark
                                    : AppTheme.textPrimaryLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        if (notification["hasLocation"] as bool? ?? false) ...[
                          Divider(height: 3.h),
                          Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'location_on',
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                                size: 20,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                'Location Available',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark
                                      ? AppTheme.textSecondaryDark
                                      : AppTheme.textSecondaryLight,
                                ),
                              ),
                              Spacer(),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                      context, '/live-map-view');
                                },
                                child: Text('View Map'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Action buttons
          Container(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareNotification(notification),
                    icon: CustomIconWidget(
                      iconName: 'share',
                      color: AppTheme.primaryLight,
                      size: 20,
                    ),
                    label: Text('Share'),
                  ),
                ),
                SizedBox(width: 4.w),
                if ((notification["type"] as String? ?? "").contains("delay") ||
                    (notification["type"] as String? ?? "").contains("route"))
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _contactDriver(notification),
                      icon: CustomIconWidget(
                        iconName: 'phone',
                        color: Colors.white,
                        size: 20,
                      ),
                      label: Text('Contact Driver'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case "emergency":
        return AppTheme.errorLight;
      case "important":
        return AppTheme.warningLight;
      default:
        return AppTheme.primaryLight;
    }
  }

  String _formatDetailedTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour >= 12 ? 'PM' : 'AM'}";
    } else if (difference.inDays == 1) {
      return "Yesterday ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour >= 12 ? 'PM' : 'AM'}";
    } else {
      return "${timestamp.month}/${timestamp.day}/${timestamp.year} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour >= 12 ? 'PM' : 'AM'}";
    }
  }
}
