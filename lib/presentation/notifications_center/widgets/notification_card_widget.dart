import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationCardWidget extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback? onTap;
  final VoidCallback? onMarkRead;
  final VoidCallback? onShare;
  final VoidCallback? onContactDriver;
  final VoidCallback? onDelete;

  const NotificationCardWidget({
    super.key,
    required this.notification,
    this.onTap,
    this.onMarkRead,
    this.onShare,
    this.onContactDriver,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priority =
        (notification["priority"] as String? ?? "standard").toLowerCase();
    final isRead = notification["isRead"] as bool? ?? false;
    final timestamp = notification["timestamp"] as DateTime? ?? DateTime.now();
    final busNumber = notification["busNumber"] as String? ?? "";
    final routeName = notification["routeName"] as String? ?? "";
    final message = notification["message"] as String? ?? "";
    final type = (notification["type"] as String? ?? "standard").toLowerCase();

    return Dismissible(
      key: Key(notification["id"].toString()),
      background: _buildSwipeBackground(context, isDark, isLeftSwipe: false),
      secondaryBackground:
          _buildSwipeBackground(context, isDark, isLeftSwipe: true),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          // Right swipe - Mark as read
          onMarkRead?.call();
        } else if (direction == DismissDirection.endToStart) {
          // Left swipe - Delete (only for non-emergency)
          if (priority != "emergency") {
            onDelete?.call();
          }
        }
      },
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart &&
            priority == "emergency") {
          return false; // Prevent deletion of emergency notifications
        }
        return true;
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
            borderRadius: BorderRadius.circular(12),
            border: _getBorderForPriority(priority),
            boxShadow: [
              BoxShadow(
                color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                offset: Offset(0, 2),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with priority indicator and timestamp
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Row(
                  children: [
                    // Priority indicator
                    Container(
                      width: 3.w,
                      height: 3.w,
                      decoration: BoxDecoration(
                        color: _getPriorityColor(priority),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 3.w),

                    // Bus and route info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (busNumber.isNotEmpty || routeName.isNotEmpty)
                            Text(
                              busNumber.isNotEmpty && routeName.isNotEmpty
                                  ? "Bus $busNumber • $routeName"
                                  : busNumber.isNotEmpty
                                      ? "Bus $busNumber"
                                      : routeName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.textPrimaryDark
                                    : AppTheme.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          SizedBox(height: 0.5.h),
                          Text(
                            _formatTimestamp(timestamp),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Read status indicator
                    if (!isRead)
                      Container(
                        width: 2.w,
                        height: 2.w,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),

              // Message content
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: priority == "emergency"
                        ? FontWeight.w600
                        : FontWeight.w400,
                    fontSize: priority == "emergency" ? 15.sp : 14.sp,
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Type indicator and actions
              Container(
                padding: EdgeInsets.all(4.w),
                child: Row(
                  children: [
                    // Type badge
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: _getTypeColor(type).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _getTypeLabel(type),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _getTypeColor(type),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    Spacer(),

                    // Quick actions
                    if (type == "delay" || type == "route_change")
                      GestureDetector(
                        onTap: onContactDriver,
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomIconWidget(
                            iconName: 'phone',
                            color: AppTheme.primaryLight,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground(BuildContext context, bool isDark,
      {required bool isLeftSwipe}) {
    final theme = Theme.of(context);

    if (isLeftSwipe) {
      // Left swipe - Delete (only for non-emergency)
      final canDelete =
          (notification["priority"] as String? ?? "standard").toLowerCase() !=
              "emergency";

      return Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 6.w),
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: canDelete ? AppTheme.errorLight : AppTheme.textDisabledLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: canDelete ? 'delete' : 'block',
              color: Colors.white,
              size: 24,
            ),
            SizedBox(height: 0.5.h),
            Text(
              canDelete ? 'Delete' : 'Protected',
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    } else {
      // Right swipe - Quick actions
      return Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 6.w),
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'mark_email_read',
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Read',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(width: 6.w),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'share',
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Share',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  Border? _getBorderForPriority(String priority) {
    switch (priority) {
      case "emergency":
        return Border.all(color: AppTheme.errorLight, width: 2);
      case "important":
        return Border.all(color: AppTheme.warningLight, width: 1.5);
      default:
        return null;
    }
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

  Color _getTypeColor(String type) {
    switch (type) {
      case "emergency":
        return AppTheme.errorLight;
      case "delay":
        return AppTheme.warningLight;
      case "arrival":
        return AppTheme.successLight;
      case "route_change":
        return AppTheme.warningLight;
      default:
        return AppTheme.primaryLight;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case "emergency":
        return "EMERGENCY";
      case "delay":
        return "DELAY";
      case "arrival":
        return "ARRIVAL";
      case "route_change":
        return "ROUTE CHANGE";
      case "departure":
        return "DEPARTURE";
      default:
        return "UPDATE";
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return "Just now";
    } else if (difference.inMinutes < 60) {
      return "${difference.inMinutes}m ago";
    } else if (difference.inHours < 24) {
      return "${difference.inHours}h ago";
    } else if (difference.inDays < 7) {
      return "${difference.inDays}d ago";
    } else {
      return "${timestamp.month}/${timestamp.day}/${timestamp.year}";
    }
  }
}
