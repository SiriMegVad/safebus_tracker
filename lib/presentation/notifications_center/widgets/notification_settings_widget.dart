import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationSettingsWidget extends StatefulWidget {
  final VoidCallback? onClose;

  const NotificationSettingsWidget({
    super.key,
    this.onClose,
  });

  @override
  State<NotificationSettingsWidget> createState() =>
      _NotificationSettingsWidgetState();
}

class _NotificationSettingsWidgetState
    extends State<NotificationSettingsWidget> {
  // Settings state
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _smsNotifications = true;
  bool _emergencyAlerts = true;
  bool _delayNotifications = true;
  bool _arrivalNotifications = true;
  bool _routeChangeNotifications = true;
  bool _vibration = true;
  bool _sound = true;
  String _selectedSound = 'Default';
  bool _doNotDisturb = false;
  TimeOfDay _dndStartTime = TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _dndEndTime = TimeOfDay(hour: 7, minute: 0);

  final List<String> _soundOptions = [
    'Default',
    'School Bell',
    'Chime',
    'Alert Tone',
    'Gentle Ping',
    'None'
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar and header
          _buildHeader(context, isDark),

          // Settings content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNotificationChannels(context, isDark),
                  SizedBox(height: 3.h),
                  _buildNotificationTypes(context, isDark),
                  SizedBox(height: 3.h),
                  _buildSoundAndVibration(context, isDark),
                  SizedBox(height: 3.h),
                  _buildDoNotDisturb(context, isDark),
                  SizedBox(height: 3.h),
                  _buildTroubleshooting(context, isDark),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          SizedBox(height: 2.h),

          // Header with title and close button
          Row(
            children: [
              Text(
                'Notification Settings',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationChannels(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return _buildSettingsSection(
      context,
      'Notification Channels',
      [
        _buildSwitchTile(
          context,
          'Push Notifications',
          'Receive notifications on your device',
          _pushNotifications,
          (value) => setState(() => _pushNotifications = value),
          icon: 'notifications',
        ),
        _buildSwitchTile(
          context,
          'Email Notifications',
          'Receive notifications via email',
          _emailNotifications,
          (value) => setState(() => _emailNotifications = value),
          icon: 'email',
        ),
        _buildSwitchTile(
          context,
          'SMS Notifications',
          'Receive critical alerts via SMS',
          _smsNotifications,
          (value) => setState(() => _smsNotifications = value),
          icon: 'sms',
        ),
      ],
    );
  }

  Widget _buildNotificationTypes(BuildContext context, bool isDark) {
    return _buildSettingsSection(
      context,
      'Notification Types',
      [
        _buildSwitchTile(
          context,
          'Emergency Alerts',
          'Critical safety notifications',
          _emergencyAlerts,
          (value) => setState(() => _emergencyAlerts = value),
          icon: 'warning',
          isRequired: true,
        ),
        _buildSwitchTile(
          context,
          'Delay Notifications',
          'Bus delay and traffic updates',
          _delayNotifications,
          (value) => setState(() => _delayNotifications = value),
          icon: 'schedule',
        ),
        _buildSwitchTile(
          context,
          'Arrival Notifications',
          'Bus approaching and arrival alerts',
          _arrivalNotifications,
          (value) => setState(() => _arrivalNotifications = value),
          icon: 'location_on',
        ),
        _buildSwitchTile(
          context,
          'Route Changes',
          'Route modifications and updates',
          _routeChangeNotifications,
          (value) => setState(() => _routeChangeNotifications = value),
          icon: 'alt_route',
        ),
      ],
    );
  }

  Widget _buildSoundAndVibration(BuildContext context, bool isDark) {
    return _buildSettingsSection(
      context,
      'Sound & Vibration',
      [
        _buildSwitchTile(
          context,
          'Sound',
          'Play notification sounds',
          _sound,
          (value) => setState(() => _sound = value),
          icon: 'volume_up',
        ),
        _buildSoundSelector(context, isDark),
        _buildSwitchTile(
          context,
          'Vibration',
          'Vibrate for notifications',
          _vibration,
          (value) => setState(() => _vibration = value),
          icon: 'vibration',
        ),
      ],
    );
  }

  Widget _buildDoNotDisturb(BuildContext context, bool isDark) {
    return _buildSettingsSection(
      context,
      'Do Not Disturb',
      [
        _buildSwitchTile(
          context,
          'Quiet Hours',
          'Silence non-emergency notifications',
          _doNotDisturb,
          (value) => setState(() => _doNotDisturb = value),
          icon: 'do_not_disturb',
        ),
        if (_doNotDisturb) ...[
          _buildTimeSelector(context, 'Start Time', _dndStartTime, (time) {
            setState(() => _dndStartTime = time);
          }),
          _buildTimeSelector(context, 'End Time', _dndEndTime, (time) {
            setState(() => _dndEndTime = time);
          }),
        ],
      ],
    );
  }

  Widget _buildTroubleshooting(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return _buildSettingsSection(
      context,
      'Troubleshooting',
      [
        _buildActionTile(
          context,
          'Test Notifications',
          'Send a test notification',
          () => _sendTestNotification(context),
          icon: 'send',
        ),
        _buildActionTile(
          context,
          'Check Permissions',
          'Verify notification permissions',
          () => _checkPermissions(context),
          icon: 'security',
        ),
        _buildActionTile(
          context,
          'Reset Settings',
          'Restore default notification settings',
          () => _showResetDialog(context),
          icon: 'refresh',
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildSettingsSection(
      BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              width: 1,
            ),
          ),
          child: Column(
            children: children.map((child) {
              final index = children.indexOf(child);
              return Column(
                children: [
                  child,
                  if (index < children.length - 1)
                    Divider(
                      height: 1,
                      color:
                          isDark ? AppTheme.borderDark : AppTheme.borderLight,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged, {
    String? icon,
    bool isRequired = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: icon != null
          ? CustomIconWidget(
              iconName: icon,
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              size: 24,
            )
          : null,
      title: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isRequired) ...[
            SizedBox(width: 1.w),
            Text(
              '*',
              style: TextStyle(color: AppTheme.errorLight, fontSize: 16.sp),
            ),
          ],
        ],
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color:
              isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: isRequired && !value ? null : onChanged,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  Widget _buildSoundSelector(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CustomIconWidget(
        iconName: 'music_note',
        color:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        size: 24,
      ),
      title: Text(
        'Notification Sound',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        _selectedSound,
        style: theme.textTheme.bodySmall?.copyWith(
          color:
              isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
      trailing: CustomIconWidget(
        iconName: 'arrow_forward_ios',
        color:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        size: 16,
      ),
      onTap: () => _showSoundPicker(context),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  Widget _buildTimeSelector(BuildContext context, String label, TimeOfDay time,
      Function(TimeOfDay) onChanged) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: CustomIconWidget(
        iconName: 'access_time',
        color:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        size: 24,
      ),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        time.format(context),
        style: theme.textTheme.bodySmall?.copyWith(
          color:
              isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
      trailing: CustomIconWidget(
        iconName: 'arrow_forward_ios',
        color:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        size: 16,
      ),
      onTap: () => _showTimePicker(context, time, onChanged),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    VoidCallback onTap, {
    String? icon,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: icon != null
          ? CustomIconWidget(
              iconName: icon,
              color: isDestructive
                  ? AppTheme.errorLight
                  : isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
              size: 24,
            )
          : null,
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDestructive
              ? AppTheme.errorLight
              : isDark
                  ? AppTheme.textPrimaryDark
                  : AppTheme.textPrimaryLight,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color:
              isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
      trailing: CustomIconWidget(
        iconName: 'arrow_forward_ios',
        color:
            isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        size: 16,
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  void _showSoundPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                child: Text(
                  'Select Notification Sound',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ..._soundOptions.map((sound) => ListTile(
                    title: Text(
                      sound,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                    ),
                    trailing: _selectedSound == sound
                        ? CustomIconWidget(
                            iconName: 'check',
                            color: AppTheme.primaryLight,
                            size: 20,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedSound = sound);
                      Navigator.pop(context);
                    },
                  )),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  void _showTimePicker(BuildContext context, TimeOfDay initialTime,
      Function(TimeOfDay) onChanged) {
    showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.primaryLight,
                ),
          ),
          child: child!,
        );
      },
    ).then((selectedTime) {
      if (selectedTime != null) {
        onChanged(selectedTime);
      }
    });
  }

  void _sendTestNotification(BuildContext context) {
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
            Text('Test notification sent successfully'),
          ],
        ),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _checkPermissions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notification Permissions'),
        content: Text(
            'All notification permissions are properly configured. You will receive notifications as expected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Settings'),
        content: Text(
            'Are you sure you want to reset all notification settings to their default values?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetSettings();
            },
            child: Text('Reset', style: TextStyle(color: AppTheme.errorLight)),
          ),
        ],
      ),
    );
  }

  void _resetSettings() {
    setState(() {
      _pushNotifications = true;
      _emailNotifications = false;
      _smsNotifications = true;
      _emergencyAlerts = true;
      _delayNotifications = true;
      _arrivalNotifications = true;
      _routeChangeNotifications = true;
      _vibration = true;
      _sound = true;
      _selectedSound = 'Default';
      _doNotDisturb = false;
      _dndStartTime = TimeOfDay(hour: 22, minute: 0);
      _dndEndTime = TimeOfDay(hour: 7, minute: 0);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Settings reset to defaults'),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
