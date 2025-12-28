import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationFilterChipsWidget extends StatelessWidget {
  final List<String> filters;
  final String selectedFilter;
  final Function(String) onFilterSelected;
  final ScrollController? scrollController;

  const NotificationFilterChipsWidget({
    super.key,
    required this.filters,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 6.h,
      child: ListView.separated(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: filters.length,
        separatorBuilder: (context, index) => SizedBox(width: 3.w),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter;
          final filterData = _getFilterData(filter);

          return GestureDetector(
            onTap: () => onFilterSelected(filter),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryLight
                    : isDark
                        ? AppTheme.surfaceDark
                        : AppTheme.surfaceLight,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryLight
                      : isDark
                          ? AppTheme.borderDark
                          : AppTheme.borderLight,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.primaryLight.withValues(alpha: 0.2),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Filter icon
                  if (filterData["icon"] != null)
                    CustomIconWidget(
                      iconName: filterData["icon"],
                      color: isSelected
                          ? Colors.white
                          : isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                      size: 16,
                    ),

                  if (filterData["icon"] != null) SizedBox(width: 2.w),

                  // Filter label
                  Text(
                    filterData["label"],
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isSelected
                          ? Colors.white
                          : isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),

                  // Badge count if available
                  if (filterData["count"] != null &&
                      filterData["count"] > 0) ...[
                    SizedBox(width: 2.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        filterData["count"].toString(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isSelected ? Colors.white : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, dynamic> _getFilterData(String filter) {
    switch (filter.toLowerCase()) {
      case "all":
        return {
          "label": "All",
          "icon": "notifications",
          "count": null,
        };
      case "emergency":
        return {
          "label": "Emergency",
          "icon": "warning",
          "count": 2,
        };
      case "delays":
        return {
          "label": "Delays",
          "icon": "schedule",
          "count": 5,
        };
      case "arrivals":
        return {
          "label": "Arrivals",
          "icon": "location_on",
          "count": 8,
        };
      case "route_changes":
        return {
          "label": "Route Changes",
          "icon": "alt_route",
          "count": 3,
        };
      case "departures":
        return {
          "label": "Departures",
          "icon": "departure_board",
          "count": 6,
        };
      default:
        return {
          "label": filter,
          "icon": "notifications",
          "count": null,
        };
    }
  }
}
