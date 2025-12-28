import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationSearchBarWidget extends StatefulWidget {
  final String? initialQuery;
  final Function(String) onSearchChanged;
  final VoidCallback? onClearSearch;
  final bool isExpanded;
  final VoidCallback? onToggleExpanded;

  const NotificationSearchBarWidget({
    super.key,
    this.initialQuery,
    required this.onSearchChanged,
    this.onClearSearch,
    this.isExpanded = false,
    this.onToggleExpanded,
  });

  @override
  State<NotificationSearchBarWidget> createState() =>
      _NotificationSearchBarWidgetState();
}

class _NotificationSearchBarWidgetState
    extends State<NotificationSearchBarWidget> {
  late TextEditingController _searchController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Column(
        children: [
          // Main search bar
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _focusNode.hasFocus
                    ? AppTheme.primaryLight
                    : isDark
                        ? AppTheme.borderDark
                        : AppTheme.borderLight,
                width: _focusNode.hasFocus ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                // Search icon
                Padding(
                  padding: EdgeInsets.only(left: 4.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    size: 20,
                  ),
                ),

                // Search input field
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: widget.onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search notifications...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppTheme.textDisabledDark
                            : AppTheme.textDisabledLight,
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                    ),
                  ),
                ),

                // Clear button
                if (_searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      widget.onClearSearch?.call();
                      widget.onSearchChanged('');
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: CustomIconWidget(
                        iconName: 'clear',
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 20,
                      ),
                    ),
                  ),

                // Filter toggle button
                GestureDetector(
                  onTap: widget.onToggleExpanded,
                  child: Container(
                    padding: EdgeInsets.all(3.w),
                    margin: EdgeInsets.only(right: 2.w),
                    decoration: BoxDecoration(
                      color: widget.isExpanded
                          ? AppTheme.primaryLight.withValues(alpha: 0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomIconWidget(
                      iconName:
                          widget.isExpanded ? 'filter_list_off' : 'filter_list',
                      color: widget.isExpanded
                          ? AppTheme.primaryLight
                          : isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Expanded search options
          if (widget.isExpanded) ...[
            SizedBox(height: 2.h),
            _buildAdvancedSearchOptions(context, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildAdvancedSearchOptions(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            'Advanced Search',
            style: theme.textTheme.titleSmall?.copyWith(
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 2.h),

          // Quick search suggestions
          Text(
            'Quick Searches',
            style: theme.textTheme.labelMedium?.copyWith(
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: 1.h),

          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
              _buildQuickSearchChip(context, 'Today', 'today'),
              _buildQuickSearchChip(context, 'This Week', 'week'),
              _buildQuickSearchChip(context, 'Emergency', 'emergency'),
              _buildQuickSearchChip(context, 'Bus Delays', 'delay'),
              _buildQuickSearchChip(context, 'Route Changes', 'route'),
            ],
          ),

          SizedBox(height: 2.h),

          // Date range selector
          Row(
            children: [
              Expanded(
                child: _buildDateRangeButton(context, 'From Date', isDark),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildDateRangeButton(context, 'To Date', isDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSearchChip(
      BuildContext context, String label, String query) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        _searchController.text = query;
        widget.onSearchChanged(query);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: AppTheme.primaryLight.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryLight.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppTheme.primaryLight,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDateRangeButton(
      BuildContext context, String label, bool isDark) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _showDatePicker(context, label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'calendar_today',
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              size: 16,
            ),
            SizedBox(width: 2.w),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context, String label) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now(),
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
    ).then((selectedDate) {
      if (selectedDate != null) {
        final formattedDate =
            "${selectedDate.month}/${selectedDate.day}/${selectedDate.year}";
        widget.onSearchChanged(formattedDate);
      }
    });
  }
}
