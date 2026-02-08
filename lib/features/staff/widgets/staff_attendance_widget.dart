import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../providers/auth_controller.dart';
import '../../../providers/feature_providers.dart';

class StaffAttendanceWidget extends ConsumerWidget {
  const StaffAttendanceWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(todayStaffAttendanceProvider);
    final user = ref.watch(authControllerProvider).value;
    if (user == null) return const SizedBox.shrink();

    return attendanceAsync.when(
      data: (attendance) {
        final hasCheckedIn = attendance?.checkIn != null;
        final hasCheckedOut = attendance?.checkOut != null;

        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: Colors.blue.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                _buildStatusIcon(hasCheckedIn, hasCheckedOut),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'أهلاً، ${user.name.split(' ')[0]} 👋',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.sp,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      _buildStatusText(attendance, hasCheckedIn, hasCheckedOut),
                    ],
                  ),
                ),
                _buildAttendanceIndicator(hasCheckedIn, hasCheckedOut),
              ],
            ),
          ),
        );
      },
      loading: () => Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
        child: _buildShimmer(),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildAttendanceIndicator(bool hasCheckedIn, bool hasCheckedOut) {
    if (hasCheckedIn && !hasCheckedOut) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flash_on_rounded, color: Colors.green, size: 14),
            SizedBox(width: 4.w),
            Text(
              'نشط الآن',
              style: TextStyle(
                color: Colors.green.shade700,
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildShimmer() {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24.r),
      ),
    );
  }

  Widget _buildStatusIcon(bool hasCheckedIn, bool hasCheckedOut) {
    Color color = Colors.grey.shade300;
    IconData icon = Icons.timer_outlined;

    if (hasCheckedIn && !hasCheckedOut) {
      color = Colors.green;
      icon = Icons.radio_button_checked;
    } else if (hasCheckedOut) {
      color = Colors.blueGrey;
      icon = Icons.verified;
    }

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22.sp),
    );
  }

  Widget _buildStatusText(
    dynamic attendance,
    bool hasCheckedIn,
    bool hasCheckedOut,
  ) {
    if (hasCheckedIn && !hasCheckedOut) {
      final isLate = attendance?.status == 'late';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الدوام الحالي: متصل منذ ${DateFormat('HH:mm').format(attendance!.checkIn!)}',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isLate)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'تم تسجيل الحضور متأخراً',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      );
    } else if (hasCheckedOut) {
      return Text(
        'تم إنهاء الدوام: ${DateFormat('HH:mm').format(attendance!.checkOut!)}',
        style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
      );
    }
    return Text(
      'بانتظار تسجيل حضورك...',
      style: TextStyle(
        fontSize: 11.sp,
        color: Colors.orange.shade700,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
