import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class NotificationFeedWidget extends StatelessWidget {
  final List<Map<String, dynamic>> notifications;
  final Function(int)? onNotificationTap;
  final Function(int)? onMarkAsRead;

  const NotificationFeedWidget({
    super.key,
    required this.notifications,
    this.onNotificationTap,
    this.onMarkAsRead,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (notifications.isEmpty) {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.all(6.w),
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
        child: Column(
          children: [
            CustomIconWidget(
              iconName: 'notifications_none',
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No notifications',
              style: theme.textTheme.titleMedium?.copyWith(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'You\'re all caught up!',
              style: theme.textTheme.bodySmall?.copyWith(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Updates',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, '/notifications-center'),
                  child: Text(
                    'View All',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF2563EB),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: notifications.length > 3 ? 3 : notifications.length,
            separatorBuilder: (context, index) => Container(
              height: 1,
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
            ),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _buildNotificationItem(
                  context, notification, index, isDark);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    Map<String, dynamic> notification,
    int index,
    bool isDark,
  ) {
    final String title = (notification['title'] as String?) ?? 'Notification';
    final String message = (notification['message'] as String?) ?? '';
    final String timestamp = (notification['timestamp'] as String?) ?? '';
    final String priority = (notification['priority'] as String?) ?? 'normal';
    final bool isRead = (notification['isRead'] as bool?) ?? false;

    return GestureDetector(
      onTap: () => onNotificationTap?.call(index),
      onLongPress: () => _showNotificationActions(context, index, isDark),
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color:
                    _getPriorityColor(priority, isDark).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: _getPriorityIcon(priority),
                  color: _getPriorityColor(priority, isDark),
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight:
                                isRead ? FontWeight.w500 : FontWeight.w600,
                            color:
                                isDark ? Colors.white : const Color(0xFF111827),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 2.w,
                          height: 2.w,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF6B7280),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    timestamp,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority, bool isDark) {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'emergency':
        return isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
      case 'medium':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
      default:
        return isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    }
  }

  String _getPriorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'emergency':
        return 'warning';
      case 'medium':
        return 'info';
      default:
        return 'notifications';
    }
  }

  void _showNotificationActions(BuildContext context, int index, bool isDark) {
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
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'mark_email_read',
                  color: isDark
                      ? const Color(0xFF10B981)
                      : const Color(0xFF059669),
                  size: 24,
                ),
                title: const Text('Mark as Read'),
                onTap: () {
                  Navigator.pop(context);
                  onMarkAsRead?.call(index);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'share',
                  color: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                  size: 24,
                ),
                title: const Text('Share with Family'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notification shared with family'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
