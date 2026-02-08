import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';
import '../../models/log_model.dart';
import 'package:intl/intl.dart';

class SystemLogsScreen extends ConsumerStatefulWidget {
  const SystemLogsScreen({super.key});

  @override
  ConsumerState<SystemLogsScreen> createState() => _SystemLogsScreenState();
}

class _SystemLogsScreenState extends ConsumerState<SystemLogsScreen> {
  String _searchQuery = '';
  String _timeFilter = 'all'; // all, today, week
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(recentLogsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'سجلات نشاطات النظام',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(recentLogsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: logsAsync.when(
              data: (logs) {
                final filteredLogs = _applyFilters(logs);

                if (filteredLogs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  itemCount: filteredLogs.length,
                  itemBuilder: (context, index) =>
                      _LogCard(log: filteredLogs[index]),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFFF59E0B)),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  List<LogModel> _applyFilters(List<LogModel> logs) {
    return logs.where((log) {
      final matchesSearch =
          log.actorName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          log.action.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          log.details.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesTime = true;
      final now = DateTime.now();
      if (_timeFilter == 'today') {
        matchesTime =
            log.timestamp.day == now.day &&
            log.timestamp.month == now.month &&
            log.timestamp.year == now.year;
      } else if (_timeFilter == 'week') {
        matchesTime = log.timestamp.isAfter(
          now.subtract(const Duration(days: 7)),
        );
      }

      return matchesSearch && matchesTime;
    }).toList();
  }

  Widget _buildFilters() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'البحث عن موظف أو إجراء...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFFF59E0B)),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 16.w,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('all', 'الكل'),
                SizedBox(width: 8.w),
                _filterChip('today', 'نشاط اليوم'),
                SizedBox(width: 8.w),
                _filterChip('week', 'آخر 7 أيام'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String id, String label) {
    final isSelected = _timeFilter == id;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) {
        if (v) setState(() => _timeFilter = id);
      },
      selectedColor: const Color(0xFFF59E0B).withValues(alpha: 0.1),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFF64748B),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.sp,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 64.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(
            _searchQuery.isEmpty
                ? 'لا توجد سجلات نشاط'
                : 'لم يتم العثور على نتائج للبحث',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final LogModel log;
  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final typeColor = _getActionColor(log.action);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              _getActionIcon(log.action),
              color: typeColor,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      log.action,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      DateFormat('hh:mm a').format(log.timestamp),
                      style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  log.details,
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 13.sp,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 12.sp,
                            color: Colors.blueGrey,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            log.actorName,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.blueGrey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _buildDateBadge(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateBadge() {
    final isToday = log.timestamp.day == DateTime.now().day;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isToday
            ? Colors.green.withValues(alpha: 0.05)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        DateFormat('MMM dd').format(log.timestamp),
        style: TextStyle(
          fontSize: 11.sp,
          color: isToday ? Colors.green : Colors.blueGrey,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getActionColor(String action) {
    if (action.contains('إضافة') || action.contains('إنشاء'))
      return Colors.green;
    if (action.contains('حذف')) return Colors.red;
    if (action.contains('تعديل') || action.contains('تحديث'))
      return Colors.blue;
    if (action.contains('دخول')) return Colors.orange;
    return Colors.indigo;
  }

  IconData _getActionIcon(String action) {
    if (action.contains('إضافة') || action.contains('إنشاء'))
      return Icons.add_circle_outline;
    if (action.contains('حذف')) return Icons.delete_outline;
    if (action.contains('تعديل') || action.contains('تحديث'))
      return Icons.edit_note;
    if (action.contains('دخول')) return Icons.login;
    if (action.contains('راتب')) return Icons.payments_outlined;
    return Icons.info_outline;
  }
}
