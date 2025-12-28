import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom AppBar widget implementing Contemporary Safety-First Minimalism
/// Provides consistent navigation and branding across the school transportation app
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final bool centerTitle;
  final VoidCallback? onBackPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final bool showNotificationBadge;
  final int notificationCount;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.centerTitle = true,
    this.onBackPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.showNotificationBadge = false,
    this.notificationCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: foregroundColor ??
              (isDark ? Colors.white : const Color(0xFF111827)),
          letterSpacing: -0.02,
        ),
      ),
      centerTitle: centerTitle,
      backgroundColor:
          backgroundColor ?? (isDark ? const Color(0xFF1E293B) : Colors.white),
      foregroundColor:
          foregroundColor ?? (isDark ? Colors.white : const Color(0xFF111827)),
      elevation: elevation,
      shadowColor: isDark ? const Color(0x1A000000) : const Color(0x0A000000),
      surfaceTintColor: Colors.transparent,
      leading: leading ??
          (showBackButton && Navigator.of(context).canPop()
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios, size: 20),
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                  tooltip: 'Back',
                )
              : null),
      actions: _buildActions(context, isDark),
    );
  }

  List<Widget>? _buildActions(BuildContext context, bool isDark) {
    final List<Widget> actionWidgets = [];

    // Add notification icon with badge if enabled
    if (showNotificationBadge) {
      actionWidgets.add(
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 24),
                onPressed: () =>
                    Navigator.pushNamed(context, '/notifications-center'),
                tooltip: 'Notifications',
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626), // Emergency red
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      notificationCount > 99
                          ? '99+'
                          : notificationCount.toString(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Add custom actions if provided
    if (actions != null) {
      actionWidgets.addAll(actions!);
    }

    // Add default menu/profile action if no custom actions
    if (actions == null && !showNotificationBadge) {
      actionWidgets.add(
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: IconButton(
            icon: const Icon(Icons.menu, size: 24),
            onPressed: () => _showAppMenu(context),
            tooltip: 'Menu',
          ),
        ),
      );
    }

    return actionWidgets.isNotEmpty ? actionWidgets : null;
  }

  void _showAppMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _AppMenuBottomSheet(),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Bottom sheet menu for app navigation
class _AppMenuBottomSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF334155) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF64748B) : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Menu title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text(
                    'Quick Navigation',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Menu items
            _MenuTile(
              icon: Icons.dashboard_outlined,
              title: 'Parent Dashboard',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/parent-dashboard');
              },
            ),
            _MenuTile(
              icon: Icons.directions_bus_outlined,
              title: 'Driver Dashboard',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/driver-dashboard');
              },
            ),
            _MenuTile(
              icon: Icons.map_outlined,
              title: 'Live Map View',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/live-map-view');
              },
            ),
            _MenuTile(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Admin Dashboard',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/admin-dashboard');
              },
            ),
            _MenuTile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notifications-center');
              },
            ),
            _MenuTile(
              icon: Icons.logout_outlined,
              title: 'Sign Out',
              isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login-screen',
                  (route) => false,
                );
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Menu tile widget for bottom sheet navigation
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color iconColor = isDestructive
        ? const Color(0xFFDC2626)
        : isDark
            ? const Color(0xFFCBD5E1)
            : const Color(0xFF6B7280);

    final Color textColor = isDestructive
        ? const Color(0xFFDC2626)
        : isDark
            ? Colors.white
            : const Color(0xFF111827);

    return ListTile(
      leading: Icon(icon, color: iconColor, size: 24),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
