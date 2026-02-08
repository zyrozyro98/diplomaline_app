import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';
import '../../models/staff_attendance_model.dart';
import '../../core/utils/app_utils.dart';

class StaffAttendanceManagementScreen extends ConsumerStatefulWidget {
  const StaffAttendanceManagementScreen({super.key});

  @override
  ConsumerState<StaffAttendanceManagementScreen> createState() =>
      _StaffAttendanceManagementScreenState();
}

class _StaffAttendanceManagementScreenState
    extends ConsumerState<StaffAttendanceManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = AppUtils.saudiNow;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('إدارة الحضور والانصراف'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showWorkingHoursSettings(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'سجل اليوم'),
            Tab(text: 'تحليلات الموظفين'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildDailyAttendanceTab(), _buildStaffInsightsTab()],
      ),
    );
  }

  Widget _buildDailyAttendanceTab() {
    final attendanceAsync = ref.watch(
      staffDailyAttendanceProvider(_selectedDate),
    );

    return Column(
      children: [
        _buildDatePicker(),
        Expanded(
          child: attendanceAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 64.sp,
                        color: Colors.grey.shade300,
                      ),
                      SizedBox(height: 16.h),
                      const Text('لا يوجد سجلات حضور لهذا اليوم'),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: list.length,
                itemBuilder: (context, index) =>
                    _AttendanceCard(attendance: list[index]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'عرض حضور تاريخ: ${DateFormat('yyyy/MM/dd').format(_selectedDate)}',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2024),
                lastDate: AppUtils.saudiNow,
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
              }
            },
            icon: const Icon(Icons.calendar_month, size: 18),
            label: const Text('تغيير التاريخ'),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffInsightsTab() {
    final leaderboardAsync = ref.watch(staffLeaderboardProvider);

    return leaderboardAsync.when(
      data: (list) {
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final staff = list[index];
            final rank = index + 1;

            return Container(
              margin: EdgeInsets.only(bottom: 16.h),
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: rank <= 3
                    ? Border.all(color: Colors.amber.shade200, width: 2)
                    : null,
              ),
              child: Row(
                children: [
                  _buildRankBadge(rank),
                  SizedBox(width: 20.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staff['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          'إجمالي الأيام: ${staff['days']} • التأخير: ${staff['late']}',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  _buildPointBadge(staff['points']),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildRankBadge(int rank) {
    Color color = Colors.grey.shade400;
    IconData? icon;
    if (rank == 1) {
      color = Colors.amber;
      icon = Icons.emoji_events_rounded;
    } else if (rank == 2) {
      color = Colors.blueGrey.shade300;
    } else if (rank == 3) {
      color = Colors.orangeAccent;
    }

    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: icon != null
            ? Icon(icon, color: color, size: 24.sp)
            : Text(
                '#$rank',
                style: TextStyle(fontWeight: FontWeight.w900, color: color),
              ),
      ),
    );
  }

  Widget _buildPointBadge(int points) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Text(
            '$points',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 13.sp,
            ),
          ),
          Text(
            'نقطة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 8.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showWorkingHoursSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _WorkingHoursDialog(),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final StaffAttendanceModel attendance;
  const _AttendanceCard({required this.attendance});

  @override
  Widget build(BuildContext context) {
    final bool isLate = attendance.status == 'late';
    final hasCheckout = attendance.checkOut != null;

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
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isLate ? Colors.red.shade50 : Colors.green.shade50,
            child: Icon(
              isLate
                  ? Icons.access_time_filled_rounded
                  : Icons.check_circle_rounded,
              color: isLate ? Colors.red : Colors.green,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendance.staffName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
                Text(
                  isLate ? 'متأخر 🔴' : 'في الموعد 🟢',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: isLate ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'حضور: ${DateFormat('HH:mm').format(attendance.checkIn!)}',
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold),
              ),
              if (hasCheckout)
                Text(
                  'انصراف: ${DateFormat('HH:mm').format(attendance.checkOut!)}',
                  style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    'نشط الآن',
                    style: TextStyle(
                      fontSize: 8.sp,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WorkingHoursDialog extends ConsumerStatefulWidget {
  const _WorkingHoursDialog();

  @override
  ConsumerState<_WorkingHoursDialog> createState() =>
      _WorkingHoursDialogState();
}

class _WorkingHoursDialogState extends ConsumerState<_WorkingHoursDialog> {
  late TextEditingController _startController;
  late TextEditingController _endController;

  @override
  void initState() {
    super.initState();
    _startController = TextEditingController();
    _endController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final hours = ref.watch(workingHoursProvider);

    return hours.when(
      data: (data) {
        _startController.text = data['start']!;
        _endController.text = data['end']!;

        return AlertDialog(
          title: const Text('إعدادات وقت الدوام'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _startController,
                decoration: const InputDecoration(
                  labelText: 'وقت بداية الدوام (HH:mm)',
                ),
              ),
              TextField(
                controller: _endController,
                decoration: const InputDecoration(
                  labelText: 'وقت نهاية الدوام (HH:mm)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(staffAttendanceRepositoryProvider)
                    .updateWorkingHours(
                      _startController.text,
                      _endController.text,
                    );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('حفظ'),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
