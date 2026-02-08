import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';
import '../chat/management_chat_center.dart';
import '../reports/reports_dashboard.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import 'salary_management_screen.dart';
import 'student_management_screen.dart';
import 'problem_management_screen.dart';
import 'system_logs_screen.dart';
import 'staff_management_screen.dart';
import '../../features/lectures/lecture_links_management_screen.dart';
import 'financial_management_screen.dart';
import '../../core/constants/enums.dart';
import 'widgets/staff_attendance_widget.dart';
import '../settings/problem_permissions_screen.dart';
import 'widgets/header_attendance_button.dart';
import 'staff_attendance_management_screen.dart';
import '../../core/utils/motivational_utils.dart';
import '../../core/widgets/onboarding_overlay.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenueAsync = ref.watch(totalRevenueProvider);
    final tasksCountAsync = ref.watch(activeTasksCountProvider);
    final user = ref.watch(authControllerProvider).value;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          drawer: const _AdminDrawer(),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(
                  context,
                  ref,
                  user,
                  innerBoxIsScrolled,
                  revenueAsync.value,
                  tasksCountAsync.value,
                ),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 16.h),
                    child: _buildIntelligenceOverview(
                      revenueAsync,
                      tasksCountAsync,
                    ),
                  ),
                ),
              ];
            },
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('التحكم المركزي', _buildShortcutGrid(context)),
                  SizedBox(height: 32.h),
                  _buildSection(
                    'الأداء المالي للجامعات',
                    _buildUniversityRevenueChart(ref),
                  ),
                  SizedBox(height: 32.h),
                  _buildSection(
                    'بلاغات تحتاج تدخل',
                    _buildPriorityProblems(context, ref),
                  ),
                  SizedBox(height: 32.h),
                  _buildSection(
                    'نشاط النظام الأخير',
                    _buildLiveActivityFeed(ref),
                  ),
                  SizedBox(height: 120.h),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showQuickActionMenu(context),
            backgroundColor: const Color(0xFF0F172A),
            icon: const Icon(Icons.bolt_rounded, color: Colors.amber),
            label: const Text(
              'إجراء سريع',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        if (user != null && !user.hasCompletedOnboarding)
          OnboardingOverlay(
            role: user.role,
            onComplete: () =>
                ref.read(authControllerProvider.notifier).completeOnboarding(),
            onSkip: () =>
                ref.read(authControllerProvider.notifier).completeOnboarding(),
          ),
      ],
    );
  }

  Widget _buildIntelligenceOverview(
    AsyncValue<double> revenue,
    AsyncValue<int> tasks,
  ) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _dataBox(
                  'السيولة النقدية',
                  revenue.when(
                    data: (v) => 'ر.س ${NumberFormat('#,###').format(v)}',
                    loading: () => '...',
                    error: (_, __) => '0',
                  ),
                  Icons.account_balance_wallet_rounded,
                  const Color(0xFF10B981),
                ),
              ),
              Container(
                width: 1,
                height: 40.h,
                color: Colors.grey.withValues(alpha: 0.1),
                margin: EdgeInsets.symmetric(horizontal: 20.w),
              ),
              Expanded(
                child: _dataBox(
                  'المهام المفتوحة',
                  tasks.when(
                    data: (v) => v.toString(),
                    loading: () => '...',
                    error: (_, __) => '!',
                  ),
                  Icons.assignment_rounded,
                  const Color(0xFF6366F1),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          _buildStatusRow(),
        ],
      ),
    );
  }

  Widget _dataBox(String label, String val, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          val,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.online_prediction_rounded,
            color: Colors.green,
            size: 14,
          ),
          SizedBox(width: 8.w),
          Text(
            'السيرفر مستقر • 28 موظف نشط الآن',
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.blueGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            'Live',
            style: TextStyle(
              fontSize: 9.sp,
              color: Colors.red,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUniversityRevenueChart(WidgetRef ref) {
    final breakdown = ref.watch(revenueByUniversityProvider);
    return breakdown.when(
      data: (data) => Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: Column(
          children: data.entries
              .take(5)
              .map(
                (e) => Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            e.key,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                          ),
                          Text(
                            'ر.س ${NumberFormat('#,###').format(e.value)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12.sp,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      LinearProgressIndicator(
                        value: 0.7,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation(
                          const Color(0xFF6366F1).withValues(alpha: 0.8),
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                        minHeight: 6.h,
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildPriorityProblems(BuildContext context, WidgetRef ref) {
    final problemsAsync = ref.watch(recentProblemsProvider);
    return problemsAsync.when(
      data: (list) {
        final high = list
            .where((p) => p.status == ProblemStatus.open)
            .take(3)
            .toList();
        if (high.isEmpty) return const Text('لا يوجد بلاغات معلقة');
        return Column(
          children: high
              .map(
                (p) => Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.priority_high_rounded,
                        color: Colors.red,
                        size: 18.sp,
                      ),
                    ),
                    title: Text(
                      p.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                    subtitle: Text(
                      'للطالب: ${p.studentId} • ${DateFormat('HH:mm').format(p.createdAt)}',
                      style: TextStyle(fontSize: 10.sp),
                    ),
                    trailing: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => const ProblemManagementScreen(),
                        ),
                      ),
                      child: const Text('معالجة'),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildLiveActivityFeed(WidgetRef ref) {
    final logsAsync = ref.watch(recentLogsProvider);
    return logsAsync.when(
      data: (logs) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.take(5).length,
          separatorBuilder: (c, i) =>
              Divider(height: 1, color: Colors.grey.shade50),
          itemBuilder: (c, i) {
            final log = logs[i];
            return ListTile(
              leading: const Icon(
                Icons.circle,
                color: Colors.blueAccent,
                size: 8,
              ),
              title: Text(
                log.action,
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${log.actorName} • ${DateFormat('HH:mm').format(log.timestamp)}',
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            );
          },
        ),
      ),
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildPremiumHeader(
    BuildContext context,
    WidgetRef ref,
    dynamic user,
    bool innerBoxIsScrolled,
    double? revenue,
    int? tasks,
  ) {
    return SliverAppBar(
      expandedHeight: 220.h,
      pinned: true,
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      forceElevated: innerBoxIsScrolled,
      actions: [
        const HeaderAttendanceButton(),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.logout_rounded,
          () => ref.read(authControllerProvider.notifier).signOut(),
        ),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.notifications_none_rounded,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const NotificationsScreen()),
          ),
        ),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.forum_outlined,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const ManagementChatCenter()),
          ),
        ),
        SizedBox(width: 20.w),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 100.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  MotivationalUtils.getGreeting(user?.name ?? "المدير العام"),
                  style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  MotivationalUtils.getMotivationalMessage(UserRole.admin),
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        color: Colors.amberAccent,
                        size: 14.sp,
                      ),
                      SizedBox(width: 8.w),
                      Flexible(
                        child: Text(
                          MotivationalUtils.getSmartNudge(
                            totalRevenue: revenue,
                            pendingTasks: tasks,
                          ),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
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

  Widget _headerIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4.w,
              height: 16.h,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        child,
      ],
    );
  }

  Widget _buildShortcutGrid(BuildContext context) {
    final shortcuts = [
      _ShortcutData(
        'المشكلات',
        'إدارة البلاغات',
        Icons.report_problem_rounded,
        Colors.orange,
      ),
      _ShortcutData(
        'دليل الطلاب',
        'البيانات الأكاديمية',
        Icons.school_rounded,
        Colors.blue,
      ),
      _ShortcutData(
        'الرواتب',
        'المستحقات مالي',
        Icons.receipt_long_rounded,
        Colors.amber,
      ),
      _ShortcutData(
        'التقارير',
        'تحليل البيانات',
        Icons.analytics_outlined,
        Colors.purple,
      ),
      _ShortcutData(
        'سجلات النظام',
        'عمليات التدقيق',
        Icons.history_edu_rounded,
        Colors.blueGrey,
      ),
      _ShortcutData(
        'المحاضرات',
        'روابط الزوم',
        Icons.link_rounded,
        Colors.indigo,
      ),
      _ShortcutData(
        'التحويلات',
        'الإدارة المالية',
        Icons.account_balance_rounded,
        Colors.teal,
      ),
      _ShortcutData(
        'إدارة الموظفين',
        'الهيكل التنظيمي',
        Icons.people_rounded,
        Colors.cyan,
      ),
      _ShortcutData(
        'إدارة الحضور',
        'متابعة البصمة',
        Icons.fingerprint_rounded,
        Colors.pink,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.4,
      ),
      itemCount: shortcuts.length,
      itemBuilder: (context, index) => _ModernShortcut(
        data: shortcuts[index],
        onTap: () => _handleShortcut(context, index),
      ),
    );
  }

  void _handleShortcut(BuildContext context, int index) {
    final screens = [
      const ProblemManagementScreen(),
      const StudentManagementScreen(),
      const SalaryManagementScreen(),
      const ReportsDashboard(),
      const SystemLogsScreen(),
      const LectureLinksManagementScreen(),
      const FinancialManagementScreen(),
      const StaffManagementScreen(),
      const StaffAttendanceManagementScreen(),
    ];
    Navigator.push(context, MaterialPageRoute(builder: (c) => screens[index]));
  }

  void _showQuickActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      builder: (c) => Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('إضافة طالب سريع'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (c) => const StudentManagementScreen(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text('تغيير إعدادات النظام'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (c) => const SettingsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutData {
  final String title, sub;
  final IconData icon;
  final Color color;
  _ShortcutData(this.title, this.sub, this.icon, this.color);
}

class _ModernShortcut extends StatelessWidget {
  final _ShortcutData data;
  final VoidCallback onTap;
  const _ModernShortcut({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(data.icon, color: data.color, size: 20.sp),
              ),
              const Spacer(),
              Text(
                data.title,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13.sp,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                data.sub,
                style: TextStyle(
                  fontSize: 9.sp,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminDrawer extends ConsumerWidget {
  const _AdminDrawer();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: Column(
        children: [
          _buildDrawerHeader(user),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              children: [
                _drawerSection('القيادة والتحكم'),
                _drawerItem(
                  Icons.dashboard_rounded,
                  'لوحة البيانات المركزية',
                  () => Navigator.pop(context),
                ),
                _drawerItem(
                  Icons.analytics_rounded,
                  'تحليلات الأداء المتقدمة',
                  () => _nav(context, const ReportsDashboard()),
                ),

                _drawerSection('إدارة الموارد البشرية'),
                _drawerItem(
                  Icons.people_alt_rounded,
                  'إدارة الكادر الوظيفي',
                  () => _nav(context, const StaffManagementScreen()),
                ),
                _drawerItem(
                  Icons.request_quote_rounded,
                  'شؤون الرواتب والأجور',
                  () => _nav(context, const SalaryManagementScreen()),
                ),
                _drawerItem(
                  Icons.fingerprint_rounded,
                  'إدارة الحضور والانصراف',
                  () => _nav(context, const StaffAttendanceManagementScreen()),
                ),

                _drawerSection('العمليات الأكاديمية'),
                _drawerItem(
                  Icons.school_rounded,
                  'قاعدة بيانات الطلاب',
                  () => _nav(context, const StudentManagementScreen()),
                ),
                _drawerItem(
                  Icons.link_rounded,
                  'إدارة روابط المحاضرات',
                  () => _nav(context, const LectureLinksManagementScreen()),
                ),

                _drawerSection('الرقابة المالية'),
                _drawerItem(
                  Icons.account_balance_rounded,
                  'مركز التدقيق المالي',
                  () => _nav(context, const FinancialManagementScreen()),
                ),

                _drawerSection('الأمان والسيادة'),
                _drawerItem(
                  Icons.security_rounded,
                  'سجلات التدقيق الأمني',
                  () => _nav(context, const SystemLogsScreen()),
                ),
                _drawerItem(
                  Icons.settings_suggest_rounded,
                  'إعدادات النظام',
                  () => _nav(context, const SettingsScreen()),
                ),
                _drawerItem(
                  Icons.admin_panel_settings_rounded,
                  'إدارة صلاحيات التبليغ',
                  () => _nav(context, const ProblemPermissionsScreen()),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10),
          _drawerItem(
            Icons.logout_rounded,
            'تسجيل الخروج',
            () => ref.read(authControllerProvider.notifier).signOut(),
            isDanger: true,
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(dynamic user) {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 32.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25.r,
            backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
            child: const Icon(Icons.shield_rounded, color: Colors.blueAccent),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'المدير العام',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                ),
                Text(
                  'بصلاحيات مطلقة',
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 9.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerSection(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 24.h, 12.w, 8.h),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.blueGrey.shade600,
          fontSize: 9.sp,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _drawerItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDanger = false,
  }) {
    return ListTile(
      onTap: onTap,
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(
        icon,
        color: isDanger ? Colors.redAccent : Colors.white70,
        size: 20.sp,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDanger ? Colors.redAccent : Colors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.normal,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    );
  }

  void _nav(BuildContext c, Widget s) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => s));
}
