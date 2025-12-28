import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RecentAlertsFeed extends StatelessWidget {
  final List<Map<String, dynamic>> alerts;

  const RecentAlertsFeed({
    super.key,
    required this.alerts,
  });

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
                'Recent Alerts',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                ),
              ),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, '/notifications-center'),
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
          alerts.isEmpty
              ? _buildEmptyState(isDark, context)
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: alerts.length > 5 ? 5 : alerts.length,
                  separatorBuilder: (context, index) => SizedBox(height: 2.h),
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    return _buildAlertItem(context, alert, isDark);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, BuildContext context) {
    return Container(
      height: 20.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: const Color(0xFF059669),
              size: 12.w,
            ),
            SizedBox(height: 2.h),
            Text(
              'No Recent Alerts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isDark ? Colors.white : const Color(0xFF111827),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 1.h),
            Text(
              'All systems are running smoothly',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? const Color(0xFF64748B)
                        : const Color(0xFF9CA3AF),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(
      BuildContext context, Map<String, dynamic> alert, bool isDark) {
    final priority = alert['priority'] as String;
    final status = alert['status'] as String;

    Color priorityColor;
    Color statusColor;

    switch (priority.toLowerCase()) {
      case 'high':
        priorityColor = const Color(0xFFDC2626);
        break;
      case 'medium':
        priorityColor = const Color(0xFFF59E0B);
        break;
      case 'low':
        priorityColor = const Color(0xFF059669);
        break;
      default:
        priorityColor = const Color(0xFF6B7280);
    }

    switch (status.toLowerCase()) {
      case 'resolved':
        statusColor = const Color(0xFF059669);
        break;
      case 'pending':
        statusColor = const Color(0xFFF59E0B);
        break;
      case 'escalated':
        statusColor = const Color(0xFFDC2626);
        break;
      default:
        statusColor = const Color(0xFF6B7280);
    }

    return GestureDetector(
      onLongPress: () => _showQuickActions(context, alert),
      child: Container(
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
              children: [
                Container(
                  padding: EdgeInsets.all(1.w),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: CustomIconWidget(
                    iconName: _getAlertIcon(alert['type'] as String),
                    color: priorityColor,
                    size: 4.w,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert['title'] as String,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF111827),
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        alert['description'] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF6B7280),
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(1.w),
                      ),
                      child: Text(
                        priority.toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: priorityColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 8.sp,
                            ),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      alert['timestamp'] as String,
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
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'directions_bus',
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFF9CA3AF),
                      size: 3.w,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'Bus ${alert['busNumber']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFF64748B)
                                : const Color(0xFF9CA3AF),
                          ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 8.sp,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getAlertIcon(String type) {
    switch (type.toLowerCase()) {
      case 'emergency':
        return 'emergency';
      case 'delay':
        return 'schedule';
      case 'breakdown':
        return 'build';
      case 'route_change':
        return 'alt_route';
      case 'weather':
        return 'cloud';
      default:
        return 'warning';
    }
  }

  void _showQuickActions(BuildContext context, Map<String, dynamic> alert) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF64748B)
                      : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const Divider(height: 1),
              _buildQuickActionTile(
                context,
                'Acknowledge',
                'check_circle',
                () {
                  Navigator.pop(context);
                  _acknowledgeAlert(context, alert);
                },
              ),
              _buildQuickActionTile(
                context,
                'Escalate',
                'priority_high',
                () {
                  Navigator.pop(context);
                  _escalateAlert(context, alert);
                },
              ),
              _buildQuickActionTile(
                context,
                'Contact Driver',
                'phone',
                () {
                  Navigator.pop(context);
                  _contactDriver(context, alert);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(
    BuildContext context,
    String title,
    String iconName,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: iconName,
        color: const Color(0xFF2563EB),
        size: 24,
      ),
      title: Text(title),
      onTap: onTap,
    );
  }

  void _acknowledgeAlert(BuildContext context, Map<String, dynamic> alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert acknowledged: ${alert['title']}'),
        backgroundColor: const Color(0xFF059669),
      ),
    );
  }

  void _escalateAlert(BuildContext context, Map<String, dynamic> alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert escalated: ${alert['title']}'),
        backgroundColor: const Color(0xFFF59E0B),
      ),
    );
  }

  void _contactDriver(BuildContext context, Map<String, dynamic> alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Contacting driver for Bus ${alert['busNumber']}'),
        backgroundColor: const Color(0xFF2563EB),
      ),
    );
  }
}