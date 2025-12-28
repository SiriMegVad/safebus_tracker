import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tab data class for custom tab configuration
class CustomTab {
  final String label;
  final IconData? icon;
  final Widget? customIcon;
  final String? badge;

  const CustomTab({
    required this.label,
    this.icon,
    this.customIcon,
    this.badge,
  });
}

/// Custom Tab Bar implementing Contemporary Safety-First Minimalism
/// Provides clear visual hierarchy for content organization
class CustomTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<CustomTab> tabs;
  final TabController? controller;
  final Function(int)? onTap;
  final bool isScrollable;
  final EdgeInsetsGeometry? labelPadding;
  final Color? indicatorColor;
  final double indicatorWeight;
  final TabBarIndicatorSize indicatorSize;
  final bool showIcons;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.isScrollable = false,
    this.labelPadding,
    this.indicatorColor,
    this.indicatorWeight = 3.0,
    this.indicatorSize = TabBarIndicatorSize.label,
    this.showIcons = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    final textSecondary =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        isScrollable: isScrollable,
        labelPadding: labelPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        indicatorColor: indicatorColor ?? primaryColor,
        indicatorWeight: indicatorWeight,
        indicatorSize: indicatorSize,
        labelColor: primaryColor,
        unselectedLabelColor: textSecondary,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.02,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.02,
        ),
        tabs: tabs
            .map((tab) => _buildTab(tab, isDark, primaryColor, textSecondary))
            .toList(),
      ),
    );
  }

  Widget _buildTab(
      CustomTab tab, bool isDark, Color primaryColor, Color textSecondary) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          if (showIcons && (tab.icon != null || tab.customIcon != null)) ...[
            if (tab.customIcon != null)
              tab.customIcon!
            else
              Icon(tab.icon, size: 20),
            const SizedBox(width: 8),
          ],

          // Label with optional badge
          if (tab.badge != null)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(tab.label),
                Positioned(
                  right: -12,
                  top: -8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color:
                          const Color(0xFFDC2626), // Emergency red for badges
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      tab.badge!,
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
            )
          else
            Text(tab.label),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);
}

/// Segmented Control style tab bar for binary choices
class CustomSegmentedTabBar extends StatelessWidget {
  final List<String> segments;
  final int selectedIndex;
  final Function(int) onSelectionChanged;
  final EdgeInsetsGeometry? padding;
  final double height;

  const CustomSegmentedTabBar({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onSelectionChanged,
    this.padding,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    final backgroundColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6);
    final textPrimary = isDark ? Colors.white : const Color(0xFF111827);
    final textSecondary =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);

    return Container(
      padding: padding ?? const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(
          segments.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () => onSelectionChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: height,
                decoration: BoxDecoration(
                  color: selectedIndex == index
                      ? (isDark ? Colors.white : primaryColor)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: selectedIndex == index
                      ? [
                          BoxShadow(
                            color: isDark
                                ? const Color(0x1A000000)
                                : const Color(0x0A000000),
                            offset: const Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    segments[index],
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selectedIndex == index
                          ? (isDark ? const Color(0xFF111827) : Colors.white)
                          : textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill-style tab bar for status filters
class CustomPillTabBar extends StatelessWidget {
  final List<String> pills;
  final int selectedIndex;
  final Function(int) onSelectionChanged;
  final ScrollController? scrollController;
  final EdgeInsetsGeometry? padding;

  const CustomPillTabBar({
    super.key,
    required this.pills,
    required this.selectedIndex,
    required this.onSelectionChanged,
    this.scrollController,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
    final textPrimary = isDark ? Colors.white : const Color(0xFF111827);
    final textSecondary =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);

    return SingleChildScrollView(
      controller: scrollController,
      scrollDirection: Axis.horizontal,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(
          pills.length,
          (index) => Padding(
            padding: EdgeInsets.only(right: index < pills.length - 1 ? 12 : 0),
            child: GestureDetector(
              onTap: () => onSelectionChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selectedIndex == index
                      ? primaryColor
                      : Colors.transparent,
                  border: Border.all(
                    color: selectedIndex == index ? primaryColor : borderColor,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pills[index],
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        selectedIndex == index ? Colors.white : textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
