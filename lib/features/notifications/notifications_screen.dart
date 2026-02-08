import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/notification_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';

final notificationsStreamProvider = StreamProvider<List<NotificationModel>>((
  ref,
) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(notificationRepositoryProvider).getMyNotifications(user.id);
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'مركز التنبيهات',
          style: TextStyle(fontWeight: FontWeight.w900, fontFamily: 'Outfit'),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(
                Icons.done_all_rounded,
                color: Color(0xFF6366F1),
              ),
              tooltip: 'قراءة الكل',
              onPressed: () => ref
                  .read(notificationRepositoryProvider)
                  .markAllAsRead(user.id),
            ),
          SizedBox(width: 8.w),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) return _buildEmptyState();
          return ListView.builder(
            padding: EdgeInsets.all(20.w),
            itemCount: notifications.length,
            itemBuilder: (context, index) =>
                _PremiumNotificationCard(notification: notifications[index]),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF6366F1)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 64.sp,
              color: Colors.blueGrey.shade200,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'لا توجد إشعارات حديثة',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 8.h),
          const Text(
            'ستصلك تنبيهات المهام والعمليات هنا فور حدوثها',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _PremiumNotificationCard extends ConsumerWidget {
  final NotificationModel notification;
  const _PremiumNotificationCard({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _getColor(notification.type);
    final icon = _getIcon(notification.type);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: notification.read
                ? Colors.black.withValues(alpha: 0.01)
                : color.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: notification.read
              ? const Color(0xFFF1F5F9)
              : color.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!notification.read) {
              ref
                  .read(notificationRepositoryProvider)
                  .markAsRead(notification.id);
            }
          },
          borderRadius: BorderRadius.circular(22.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Icon(icon, color: color, size: 22.sp),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: notification.read
                                    ? FontWeight.bold
                                    : FontWeight.w900,
                                fontSize: 13.sp,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          if (!notification.read)
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        notification.body,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: const Color(0xFF64748B),
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _formatTime(notification.createdAt),
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: const Color(0xFF94A3B8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return DateFormat('yyyy/MM/dd HH:mm').format(date);
  }

  Color _getColor(NotificationType type) {
    switch (type) {
      case NotificationType.task:
        return const Color(0xFF6366F1);
      case NotificationType.payment:
        return const Color(0xFF10B981);
      case NotificationType.attendance:
        return const Color(0xFFF59E0B);
      case NotificationType.problem:
        return const Color(0xFFEF4444);
      case NotificationType.system:
        return const Color(0xFF64748B);
    }
  }

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.task:
        return Icons.assignment_outlined;
      case NotificationType.payment:
        return Icons.account_balance_wallet_outlined;
      case NotificationType.attendance:
        return Icons.timer_outlined;
      case NotificationType.problem:
        return Icons.report_problem_outlined;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }
}
