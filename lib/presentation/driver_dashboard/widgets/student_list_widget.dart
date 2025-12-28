import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StudentListWidget extends StatefulWidget {
  final List<Map<String, dynamic>> students;
  final Function(int, bool) onAttendanceChanged;
  final VoidCallback onMarkAllPresent;

  const StudentListWidget({
    super.key,
    required this.students,
    required this.onAttendanceChanged,
    required this.onMarkAllPresent,
  });

  @override
  State<StudentListWidget> createState() => _StudentListWidgetState();
}

class _StudentListWidgetState extends State<StudentListWidget> {
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, present, absent, not_marked

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filteredStudents = _getFilteredStudents();

    return Container(
      width: double.infinity,
      height: 50.h,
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
          // Header with search and filters
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF475569)
                                : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'search',
                              color: isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF6B7280),
                              size: 5.w,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: TextField(
                                onChanged: (value) =>
                                    setState(() => _searchQuery = value),
                                decoration: InputDecoration(
                                  hintText: 'Search students...',
                                  border: InputBorder.none,
                                  hintStyle:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? const Color(0xFF64748B)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF111827),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    GestureDetector(
                      onTap: widget.onMarkAllPresent,
                      child: Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CustomIconWidget(
                          iconName: 'done_all',
                          color: Colors.white,
                          size: 5.w,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
                // Filter pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterPill(
                          'All', 'all', filteredStudents.length, isDark),
                      SizedBox(width: 3.w),
                      _buildFilterPill(
                        'Present',
                        'present',
                        widget.students
                            .where((s) => s['isPresent'] == true)
                            .length,
                        isDark,
                      ),
                      SizedBox(width: 3.w),
                      _buildFilterPill(
                        'Absent',
                        'absent',
                        widget.students
                            .where((s) => s['isPresent'] == false)
                            .length,
                        isDark,
                      ),
                      SizedBox(width: 3.w),
                      _buildFilterPill(
                        'Not Marked',
                        'not_marked',
                        widget.students
                            .where((s) => s['isPresent'] == null)
                            .length,
                        isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Student list
          Expanded(
            child: filteredStudents.isEmpty
                ? _buildEmptyState(context, isDark)
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      return _buildStudentCard(context, student, index, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String value, int count, bool isDark) {
    final isSelected = _filterStatus == value;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => setState(() => _filterStatus = value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2563EB)
                : (isDark ? const Color(0xFF475569) : const Color(0xFFE2E8F0)),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? Colors.white
                    : (isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF6B7280)),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 1.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : (isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF6B7280)),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, Map<String, dynamic> student,
      int index, bool isDark) {
    final theme = Theme.of(context);
    final isPresent = student['isPresent'] as bool?;

    return Container(
      margin: EdgeInsets.only(bottom: 3.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getAttendanceColor(isPresent).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Student photo
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getAttendanceColor(isPresent),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CustomImageWidget(
                imageUrl: student['photo'] as String,
                width: 15.w,
                height: 15.w,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SizedBox(width: 4.w),

          // Student info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student['name'] as String,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isDark ? Colors.white : const Color(0xFF111827),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'school',
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF6B7280),
                      size: 4.w,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'Grade ${student['grade']} • ID: ${student['studentId']}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'location_on',
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF6B7280),
                      size: 4.w,
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        student['stopName'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Attendance controls
          Column(
            children: [
              GestureDetector(
                onTap: () => _markAttendance(index, true),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: isPresent == true
                        ? const Color(0xFF10B981)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981),
                      width: 1,
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'check',
                    color: isPresent == true
                        ? Colors.white
                        : const Color(0xFF10B981),
                    size: 5.w,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              GestureDetector(
                onTap: () => _markAttendance(index, false),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: isPresent == false
                        ? const Color(0xFFDC2626)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFDC2626),
                      width: 1,
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: isPresent == false
                        ? Colors.white
                        : const Color(0xFFDC2626),
                    size: 5.w,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'search_off',
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
            size: 15.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'No students found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Try adjusting your search or filter',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredStudents() {
    List<Map<String, dynamic>> filtered = widget.students;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((student) {
        final name = (student['name'] as String).toLowerCase();
        final studentId = (student['studentId'] as String).toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || studentId.contains(query);
      }).toList();
    }

    // Apply status filter
    switch (_filterStatus) {
      case 'present':
        filtered = filtered.where((s) => s['isPresent'] == true).toList();
        break;
      case 'absent':
        filtered = filtered.where((s) => s['isPresent'] == false).toList();
        break;
      case 'not_marked':
        filtered = filtered.where((s) => s['isPresent'] == null).toList();
        break;
    }

    return filtered;
  }

  Color _getAttendanceColor(bool? isPresent) {
    if (isPresent == true) return const Color(0xFF10B981);
    if (isPresent == false) return const Color(0xFFDC2626);
    return const Color(0xFF6B7280);
  }

  void _markAttendance(int index, bool isPresent) {
    HapticFeedback.lightImpact();
    widget.onAttendanceChanged(index, isPresent);
  }
}
