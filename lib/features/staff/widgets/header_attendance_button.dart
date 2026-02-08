import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/app_utils.dart';
import '../../../providers/auth_controller.dart';
import '../../../providers/feature_providers.dart';

class HeaderAttendanceButton extends ConsumerWidget {
  const HeaderAttendanceButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(todayStaffAttendanceProvider);
    final user = ref.watch(authControllerProvider).value;

    // If not logged in, don't show
    if (user == null) return const SizedBox.shrink();

    final leaderboardAsync = ref.watch(staffLeaderboardProvider);

    return attendanceAsync.when(
      data: (attendance) {
        final hasCheckedIn = attendance?.checkIn != null;
        final hasCheckedOut = attendance?.checkOut != null;

        // Leaderboard context for motivation
        final userRank = leaderboardAsync.maybeWhen(
          data: (list) {
            final idx = list.indexWhere((s) => s['id'] == user.id);
            return idx != -1 ? idx + 1 : null;
          },
          orElse: () => null,
        );

        Widget? badge;
        if (userRank != null && userRank <= 3) {
          badge = Container(
            margin: EdgeInsets.only(left: 4.w),
            child: Icon(
              Icons.stars_rounded,
              color: userRank == 1 ? Colors.amber : Colors.blueGrey.shade100,
              size: 14.sp,
            ),
          );
        }

        if (hasCheckedOut) {
          return _buildButton(
            context,
            label: 'تم الانتهاء',
            icon: Icons.check_circle_outline,
            color: Colors.grey,
            badge: badge,
            onTap: () => AppUtils.showSnackBar(
              context,
              'تم تسجيل انصرافك لهذا اليوم، يعطيك العافية!',
            ),
          );
        } else if (hasCheckedIn) {
          return _buildButton(
            context,
            label: 'تسجيل انصراف',
            icon: Icons.logout_rounded,
            color: Colors.orange,
            badge: badge,
            onTap: () => _handleCheckOut(context, ref, user.id, user.name),
          );
        } else {
          return _buildButton(
            context,
            label: 'تسجيل حضور',
            icon: Icons.login_rounded,
            color: Colors.green,
            badge: badge,
            onTap: () => _handleCheckIn(context, ref, user.id, user.name),
          );
        }
      },
      loading: () => const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    // Determine if we are in a dark header context (usually yes for headers)
    // We'll use a glassmorphism style or simple white/transparent button
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badge != null) badge,
                Icon(icon, color: Colors.white, size: 16.sp),
                SizedBox(width: 8.w),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleCheckIn(
    BuildContext context,
    WidgetRef ref,
    String uid,
    String name,
  ) async {
    try {
      await ref.read(staffAttendanceRepositoryProvider).checkIn(uid, name);
      if (context.mounted) {
        _showMotivationDialog(context, isCheckIn: true, name: name);
      }
    } catch (e) {
      if (context.mounted) {
        AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
      }
    }
  }

  Future<void> _handleCheckOut(
    BuildContext context,
    WidgetRef ref,
    String uid,
    String name,
  ) async {
    // Confirm check out
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تأكيد الانصراف'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الانصراف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('تأكيد الانصراف'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(staffAttendanceRepositoryProvider).checkOut(uid);
        if (context.mounted) {
          _showMotivationDialog(context, isCheckIn: false, name: name);
        }
      } catch (e) {
        if (context.mounted) {
          AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
        }
      }
    }
  }

  void _showMotivationDialog(
    BuildContext context, {
    required bool isCheckIn,
    required String name,
  }) {
    final firstName = name.split(' ')[0];
    final message = _getMotivationMessage(isCheckIn, firstName);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: (isCheckIn ? Colors.green : Colors.orange).withOpacity(
                    0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCheckIn
                      ? Icons.wb_sunny_rounded
                      : Icons.nights_stay_rounded,
                  color: isCheckIn ? Colors.green : Colors.orange,
                  size: 40.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                isCheckIn ? 'صباح النشاط والإنجاز! ☀️' : 'كفيت ووفيت! 🌟',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.blueGrey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(c),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCheckIn ? Colors.green : Colors.indigo,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text('حسناً، شكراً'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMotivationMessage(bool isCheckIn, String name) {
    if (isCheckIn) {
      final messages = [
        'أهلاً بك يا $name! أتمنى لك يوماً مليئاً بالإنتاجية والنجاح. نحن فخورون بوجودك معنا.',
        'صباح الخير يا $name! طاقتك الإيجابية تصنع الفرق دائماً. انطلق لتحقيق أهداف اليوم!',
        'بداية موفقة يا $name. تذكر أن كل مهمة تنجزها تقربنا خطوة نحو النجاح الكبير.',
        'مرحباً $name! جاهز للتحدي؟ يومك سعيد ومليء بالإنجازات الرائعة.',
      ];
      return messages[Random().nextInt(messages.length)];
    } else {
      final messages = [
        'يعطيك العافية يا $name! شكراً لكل ما قدمته اليوم. استمتع بقسط من الراحة.',
        'مجهود رائع اليوم يا $name. نتطلع لرؤيتك غداً بطاقة متجددة!',
        'شكراً لتفانيك يا $name. عملك المميز هو سبب نجاحنا. تصبح على خير!',
        'يوم حافل بالإنجازات يا $name! خذ قسطاً من الراحة الآن، غداً يوم أجمل بإذن الله.',
      ];
      return messages[Random().nextInt(messages.length)];
    }
  }
}
