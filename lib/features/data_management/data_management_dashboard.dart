import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/enums.dart';
import '../../models/student_model.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../students/add_student_screen.dart';
import 'data_verification_screen.dart';
import '../staff/widgets/staff_attendance_widget.dart';
import '../chat/staff_chat_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../core/utils/app_utils.dart';
import '../../models/problem_model.dart';
import 'package:intl/intl.dart';
import '../staff/widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';

class DataManagementDashboard extends ConsumerStatefulWidget {
  const DataManagementDashboard({super.key});

  @override
  ConsumerState<DataManagementDashboard> createState() =>
      _DataManagementDashboardState();
}

class _DataManagementDashboardState
    extends ConsumerState<DataManagementDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  StudentStatus? _statusFilter;
  String? _universityFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsListProvider(''));
    final uniAsync = ref.watch(universitiesProvider);
    final user = ref.watch(authControllerProvider).value;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(context, user, innerBoxIsScrolled),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                SliverToBoxAdapter(
                  child: _buildIntelligenceStats(studentsAsync),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    PreferredSize(
                      preferredSize: Size.fromHeight(48.h),
                      child: Container(
                        color: const Color(0xFFF1F5F9),
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: const Color(0xFF6366F1),
                          unselectedLabelColor: const Color(0xFF64748B),
                          indicatorColor: const Color(0xFF6366F1),
                          indicatorWeight: 3,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.sp,
                          ),
                          tabs: const [
                            Tab(text: 'إدارة الطلاب'),
                            Tab(text: 'أرشيف المنسحبين'),
                            Tab(text: 'التحقق من البيانات'),
                            Tab(text: 'بلاغات واردة'),
                            Tab(text: 'بلاغات صادرة'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildStudentsTab(studentsAsync, uniAsync, false),
                _buildStudentsTab(studentsAsync, uniAsync, true),
                const DataVerificationScreen(),
                const _IncomingProblemsTab(),
                const _OutgoingProblemsTab(),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const AddStudentScreen()),
            ),
            backgroundColor: const Color(0xFF0F172A),
            icon: const Icon(
              Icons.person_add_rounded,
              color: Color(0xFF6366F1),
            ),
            label: const Text(
              'إضافة طالب',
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

  Widget _buildPremiumHeader(
    BuildContext context,
    dynamic user,
    bool innerBoxIsScrolled,
  ) {
    return SliverAppBar(
      expandedHeight: 180.h,
      pinned: true,
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      actions: [
        const HeaderAttendanceButton(),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.logout_rounded,
          () => ref.read(authControllerProvider.notifier).signOut(),
        ),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.notifications_outlined,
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
            MaterialPageRoute(builder: (c) => const StaffChatScreen()),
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
              colors: [Color(0xFF6366F1), Color(0xFF1E293B)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'مركز التحكم بالبيانات • Command Center',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'مرحباً، ${user?.name.split(' ')[0] ?? "المسؤول"} 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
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
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildIntelligenceStats(AsyncValue<List<StudentModel>> studentsAsync) {
    return studentsAsync.maybeWhen(
      data: (list) {
        final total = list.length;
        final active = list
            .where((s) => s.status == StudentStatus.active)
            .length;
        return Padding(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
          child: Row(
            children: [
              Expanded(
                child: _miniStat('إجمالي المقيدين', '$total', Colors.blue),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _miniStat('نشطين حالياً', '$active', Colors.green),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox(),
    );
  }

  Widget _miniStat(String label, String val, Color c) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            val,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0F172A),
            ),
          ),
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
    );
  }

  Widget _buildStudentsTab(
    AsyncValue<List<StudentModel>> studentsAsync,
    AsyncValue<List<String>> uniAsync,
    bool withdrawn,
  ) {
    return Column(
      children: [
        _buildAdvancedFilter(uniAsync, withdrawn),
        Expanded(
          child: studentsAsync.when(
            data: (list) {
              final filtered = list.where((s) {
                final matchQuery =
                    s.name.contains(_searchQuery) ||
                    s.phone.contains(_searchQuery) ||
                    s.university.contains(_searchQuery);
                final matchStatus = withdrawn
                    ? (s.status == StudentStatus.withdrawn)
                    : (s.status != StudentStatus.withdrawn &&
                          (_statusFilter == null || s.status == _statusFilter));
                final matchUni =
                    _universityFilter == null ||
                    s.university == _universityFilter;
                return matchQuery && matchStatus && matchUni;
              }).toList();

              if (filtered.isEmpty)
                return const Center(child: Text('لا توجد بيانات مطابقة'));

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                itemCount: filtered.length,
                itemBuilder: (c, i) => _StudentCard(student: filtered[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedFilter(
    AsyncValue<List<String>> uniAsync,
    bool withdrawn,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'البحث الشامل (الاسم، الجوال، الجامعة...)',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF6366F1)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (!withdrawn) ...[
                  _filterChip(null, 'الكل'),
                  _filterChip(StudentStatus.active, 'نشط'),
                  _filterChip(StudentStatus.suspended, 'موقف'),
                ],
                const VerticalDivider(),
                uniAsync.maybeWhen(
                  data: (l) =>
                      Row(children: l.map((u) => _uniChip(u)).toList()),
                  orElse: () => const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(StudentStatus? s, String label) {
    final selected = _statusFilter == s;
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (v) => setState(() => _statusFilter = s),
      ),
    );
  }

  Widget _uniChip(String u) {
    final selected = _universityFilter == u;
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: ChoiceChip(
        label: Text(u),
        selected: selected,
        onSelected: (v) => setState(() => _universityFilter = v ? u : null),
      ),
    );
  }
}

class _StudentCard extends ConsumerWidget {
  final StudentModel student;
  const _StudentCard({required this.student});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  student.name[0],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6366F1),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${student.university} • ${student.specialization}',
                      style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              _statusIndicator(student.status),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _actionIcon(
                Icons.edit_note_rounded,
                'تعديل',
                Colors.blue,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => AddStudentScreen(student: student),
                  ),
                ),
              ),
              _actionIcon(
                Icons.vpn_key_rounded,
                'المنصة',
                Colors.orange,
                () => _showCreds(context),
              ),
              _actionIcon(
                Icons.history_rounded,
                'السجل',
                Colors.indigo,
                () => _showHistory(context, ref),
              ),
              _actionIcon(
                Icons.remove_circle_outline,
                'سحب',
                Colors.red,
                () => _handleWithdraw(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleWithdraw(BuildContext context, WidgetRef ref) async {
    if (student.status == StudentStatus.withdrawn) {
      AppUtils.showSnackBar(context, 'الطالب منسحب بالفعل', isError: true);
      return;
    }

    final ok = await AppUtils.showConfirmDialog(
      context,
      'تأكيد انسحاب',
      'هل أنت متأكد من تغيير حالة الطالب ${student.name} إلى منسحب؟',
    );

    if (ok == true) {
      await ref
          .read(studentRepositoryProvider)
          .updateStudentStatus(student.id, StudentStatus.withdrawn);

      final user = ref.read(authControllerProvider).value;
      if (user != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: user.id,
              actorName: user.name,
              action: 'سحب طالب',
              details: 'تم تغيير حالة الطالب ${student.name} إلى منسحب',
            );
      }
      AppUtils.showSnackBar(context, 'تم تحديث الحالة بنجاح');
    }
  }

  void _showHistory(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (c) => _StudentHistorySheet(student: student),
    );
  }

  Widget _statusIndicator(StudentStatus s) {
    Color c = Colors.green;
    String label = 'نشط';
    if (s == StudentStatus.suspended) {
      c = Colors.orange;
      label = 'موقف';
    }
    if (s == StudentStatus.withdrawn) {
      c = Colors.red;
      label = 'منسحب';
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(color: c, fontSize: 9.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _actionIcon(IconData i, String l, Color c, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(i, color: c, size: 20.sp),
          Text(
            l,
            style: TextStyle(
              fontSize: 8.sp,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreds(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('بيانات منصة الطالب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('المستخدم'),
              subtitle: Text(student.platformUsername),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: student.platformUsername),
                ),
              ),
            ),
            ListTile(
              title: const Text('كلمة المرور'),
              subtitle: Text(student.platformPassword),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: student.platformPassword),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomingProblemsTab extends ConsumerWidget {
  const _IncomingProblemsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);
    final user = ref.watch(authControllerProvider).value;

    return problems.when(
      data: (l) {
        final targeted = l.where((p) {
          // Incoming: Assigned to them OR specific data types
          return p.assignedTo == user?.id ||
              p.type == ProblemType.dataCorrection ||
              p.type == ProblemType.withdrawnStudent ||
              p.type == ProblemType.platform;
        }).toList();

        if (targeted.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  size: 60.sp,
                  color: Colors.indigo.withOpacity(0.1),
                ),
                SizedBox(height: 16.h),
                const Text(
                  'لا توجد بلاغات بيانات واردة للمراجعة',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: targeted.length,
          itemBuilder: (c, i) =>
              _DataProblemCard(problem: targeted[i], isIncoming: true),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

class _OutgoingProblemsTab extends ConsumerWidget {
  const _OutgoingProblemsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);
    final user = ref.watch(authControllerProvider).value;

    return problems.when(
      data: (l) {
        final myReports = l.where((p) => p.reportedBy == user?.id).toList();

        if (myReports.isEmpty) {
          return const Center(
            child: Text(
              'لم تقم بإرسال أي بلاغات حالياً',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: myReports.length,
          itemBuilder: (c, i) =>
              _DataProblemCard(problem: myReports[i], isIncoming: false),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}

class _DataProblemCard extends ConsumerWidget {
  final ProblemModel problem;
  final bool isIncoming;
  const _DataProblemCard({required this.problem, required this.isIncoming});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = problem.studentId != null
        ? ref.watch(studentByIdProvider(problem.studentId!))
        : const AsyncValue<StudentModel?>.data(null);
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
        border: Border.all(
          color: problem.priority.color.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: problem.status.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  problem.status.arabicName,
                  style: TextStyle(
                    color: problem.status.color,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${AppUtils.formatRelativeTime(problem.createdAt)}',
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              CircleAvatar(
                radius: 12.r,
                backgroundColor: Colors.indigo.withValues(alpha: 0.1),
                child: Icon(
                  Icons.description_outlined,
                  size: 14.sp,
                  color: Colors.indigo,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                problem.type.arabicName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SelectableText(
            problem.description,
            style: TextStyle(fontSize: 12.sp, color: const Color(0xFF334155)),
          ),

          if (problem.solution != null) ...[
            const Divider(),
            _infoRow(
              Icons.check_circle_outline,
              'التحديث: ${problem.solution}',
              color: Colors.green,
            ),
          ],

          if (isIncoming &&
              problem.status != ProblemStatus.resolved &&
              problem.status != ProblemStatus.closed) ...[
            SizedBox(height: 16.h),
            studentAsync.maybeWhen(
              data: (student) => student != null
                  ? SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showActionMenu(context, ref, student),
                        icon: const Icon(
                          Icons.manage_accounts_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'التعامل مع البلاغ (تعديل - انسحاب - رد - إغلاق)',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    )
                  : const Center(child: Text('الطالب غير موجود')),
              orElse: () => const SizedBox(),
            ),
          ],
        ],
      ),
    );
  }

  void _showActionMenu(
    BuildContext context,
    WidgetRef ref,
    StudentModel student,
  ) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (c) => Container(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التعامل مع البلاغ: ${student.name}',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            _menuItem(
              icon: Icons.edit_note_rounded,
              label: 'تعديل بيانات الطالب',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(c);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => AddStudentScreen(student: student),
                  ),
                );
              },
            ),
            _menuItem(
              icon: Icons.remove_circle_outline,
              label: 'تسجيل انسحاب الطالب',
              color: Colors.red,
              onTap: () {
                Navigator.pop(c);
                _handleQuickWithdraw(context, ref, student);
              },
            ),
            _menuItem(
              icon: Icons.reply_rounded,
              label: 'إرسال رد (قيد المعالجة)',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(c);
                _handleReply(context, ref);
              },
            ),
            _menuItem(
              icon: Icons.check_circle_outline,
              label: 'تصحيح البيانات وإغلاق البلاغ',
              color: Colors.green,
              onTap: () {
                Navigator.pop(c);
                _handleResolution(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    );
  }

  void _handleReply(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const Text('إرسال رد على البلاغ'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب الرد أو التحديث هنا...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                AppUtils.showSnackBar(
                  context,
                  'يرجى كتابة الرد أولاً',
                  isError: true,
                );
                return;
              }
              await ref
                  .read(problemRepositoryProvider)
                  .updateProblemStatus(
                    problem.id,
                    ProblemStatus.inProgress,
                    solution: controller.text.trim(),
                  );
              if (c.mounted) {
                Navigator.pop(c);
                AppUtils.showSnackBar(context, 'تم إرسال الرد وتحديث الحالة');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('إرسال الرد'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: color ?? Colors.blueGrey),
        SizedBox(width: 8.w),
        Expanded(
          child: SelectableText(
            text,
            style: TextStyle(fontSize: 11.sp, color: color ?? Colors.blueGrey),
          ),
        ),
      ],
    );
  }

  void _handleResolution(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const Text('تصحيح البيانات والحل'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب ما تم تصحيحه من بيانات...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                AppUtils.showSnackBar(
                  context,
                  'يرجى كتابة الرد أولاً',
                  isError: true,
                );
                return;
              }
              await ref
                  .read(problemRepositoryProvider)
                  .updateProblemStatus(
                    problem.id,
                    ProblemStatus.resolved,
                    solution: controller.text.trim(),
                  );
              if (c.mounted) {
                Navigator.pop(c);
                AppUtils.showSnackBar(context, 'تم تحديث حالة البلاغ بنجاح');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('تم التصحيح'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleQuickWithdraw(
    BuildContext context,
    WidgetRef ref,
    StudentModel student,
  ) async {
    final ok = await AppUtils.showConfirmDialog(
      context,
      'تأكيد انسحاب',
      'هل أنت متأكد من تغيير حالة الطالب ${student.name} إلى منسحب؟',
    );

    if (ok == true) {
      await ref
          .read(studentRepositoryProvider)
          .updateStudentStatus(student.id, StudentStatus.withdrawn);

      final user = ref.read(authControllerProvider).value;
      if (user != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: user.id,
              actorName: user.name,
              action: 'سحب طالب (من البلاغات)',
              details: 'تم سحب الطالب ${student.name} بناءً على بلاغ وارد',
            );
      }
      AppUtils.showSnackBar(context, 'تم سحب الطالب بنجاح');
    }
  }
}

class _StudentHistorySheet extends ConsumerWidget {
  final StudentModel student;
  const _StudentHistorySheet({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We filter recent logs for mentions of student name or ID in details
    final logsAsync = ref.watch(recentLogsProvider);

    return Container(
      height: 0.7.sh,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(24.w),
            child: Row(
              children: [
                const Icon(Icons.history_rounded, color: Colors.blue),
                SizedBox(width: 12.w),
                Text(
                  'سجل العمليات: ${student.name}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: logsAsync.when(
              data: (list) {
                final filtered = list
                    .where(
                      (l) =>
                          l.details.contains(student.name) ||
                          l.details.contains(student.id),
                    )
                    .toList();
                if (filtered.isEmpty)
                  return const Center(
                    child: Text('لا يوجد سجل عمليات لهذا الطالب'),
                  );

                return ListView.builder(
                  padding: EdgeInsets.all(24.w),
                  itemCount: filtered.length,
                  itemBuilder: (c, i) {
                    final log = filtered[i];
                    return Container(
                      margin: EdgeInsets.only(bottom: 16.h),
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                log.action,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                DateFormat(
                                  'yyyy/MM/dd HH:mm',
                                ).format(log.timestamp),
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Text(log.details, style: TextStyle(fontSize: 11.sp)),
                          SizedBox(height: 4.h),
                          Text(
                            'بواسطة: ${log.actorName}',
                            style: TextStyle(
                              fontSize: 9.sp,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('$e'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final PreferredSizeWidget _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(context, shrinkOffset, overlapsContent) => _tabBar;
  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
