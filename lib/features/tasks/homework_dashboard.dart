import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/motivational_utils.dart';
import '../../models/problem_model.dart';
import '../../models/task_model.dart';
import '../../models/student_model.dart';

import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';
import '../chat/staff_chat_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../staff/widgets/staff_attendance_widget.dart';
import '../../features/lectures/lecture_link_submission_dialog.dart';
import '../staff/widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';

final activeHomeworkTabProvider = StateProvider<int>((ref) => 0);
final selectedTaskForSolutionProvider = StateProvider<TaskModel?>(
  (ref) => null,
);

class HomeworkDashboard extends ConsumerStatefulWidget {
  const HomeworkDashboard({super.key});

  @override
  ConsumerState<HomeworkDashboard> createState() => _HomeworkDashboardState();
}

class _HomeworkDashboardState extends ConsumerState<HomeworkDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).value;
    final currentTab = ref.watch(activeHomeworkTabProvider);

    if (_tabController.index != currentTab) {
      _tabController.animateTo(currentTab);
    }

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(context, user, innerBoxIsScrolled),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                SliverToBoxAdapter(child: const _DashboardStats()),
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
                          onTap: (index) =>
                              ref
                                      .read(activeHomeworkTabProvider.notifier)
                                      .state =
                                  index,
                          labelColor: const Color(0xFF2563EB),
                          unselectedLabelColor: const Color(0xFF64748B),
                          indicatorColor: const Color(0xFF2563EB),
                          indicatorWeight: 3,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.sp,
                          ),
                          tabs: const [
                            Tab(text: 'الواجبات والكويزات'),
                            Tab(text: 'بلاغات الطلاب'),
                            Tab(text: 'إدارة الطلاب'),
                            Tab(text: 'العمليات الأخيرة'),
                            Tab(text: 'الواجبات المحفوظة'),
                            Tab(text: 'مساعد AI'),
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
              children: const [
                _RequestsTab(),
                _AlertsTab(),
                _StudentManagementTab(),
                _RecentOperationsTab(),
                _SavedTasksTab(),
                _AIChatTab(),
              ],
            ),
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF3730A3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const LectureLinkSubmissionDialog(),
                );
              },
              label: Row(
                children: [
                  Text(
                    'إرسال رابط محاضرة',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              icon: const Icon(Icons.add_link_rounded),
              backgroundColor: Colors.transparent,
              elevation: 0,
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
              colors: [Color(0xFF4F46E5), Color(0xFF1E1B4B)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  MotivationalUtils.getGreeting(user?.name ?? "المتخصص"),
                  style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  MotivationalUtils.getMotivationalMessage(UserRole.homework),
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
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
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }
}

class _DashboardStats extends ConsumerWidget {
  const _DashboardStats();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              'نشط',
              tasksAsync.maybeWhen(
                data: (l) =>
                    '${l.where((t) => (t.status == TaskStatus.pending || t.status == TaskStatus.inProgress) && (t.type == TaskType.homework || t.type == TaskType.quiz)).length}',
                orElse: () => '0',
              ),
              Colors.orange,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _statCard(
              'منجز',
              tasksAsync.maybeWhen(
                data: (l) =>
                    '${l.where((t) => t.status == TaskStatus.completed && (t.type == TaskType.homework || t.type == TaskType.quiz)).length}',
                orElse: () => '0',
              ),
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String val, Color c) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Text(
            val,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: c,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _RequestsTab extends ConsumerStatefulWidget {
  const _RequestsTab();
  @override
  ConsumerState<_RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends ConsumerState<_RequestsTab> {
  String query = '';
  String? _selectedUniversity;
  String? _selectedSpecialization;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return Column(
      children: [
        _buildAdvancedHeader(universitiesAsync, specializationsAsync),
        Expanded(
          child: tasksAsync.when(
            data: (list) {
              final targeted = list.where((t) {
                final isType =
                    t.type == TaskType.homework || t.type == TaskType.quiz;
                final isPending =
                    t.status == TaskStatus.pending ||
                    t.status == TaskStatus.inProgress;
                final matchesSearch =
                    t.title.toLowerCase().contains(query.toLowerCase()) ||
                    t.studentName.toLowerCase().contains(query.toLowerCase());
                final matchesUni =
                    _selectedUniversity == null ||
                    t.studentUniversity == _selectedUniversity;
                final matchesSpec =
                    _selectedSpecialization == null ||
                    t.studentSpecialization == _selectedSpecialization;

                return isType &&
                    isPending &&
                    matchesSearch &&
                    matchesUni &&
                    matchesSpec;
              }).toList();

              if (targeted.isEmpty) {
                return _buildEmptyState('لا توجد واجبات مطابقة حالياً');
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                itemCount: targeted.length,
                itemBuilder: (c, i) => _TaskCard(task: targeted[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedHeader(
    AsyncValue<List<String>> universitiesAsync,
    AsyncValue<List<String>> specializationsAsync,
  ) {
    return Container(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: 'البحث عن مهمة أو طالب...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Colors.indigo,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: universitiesAsync.maybeWhen(
                  data: (list) => _dropdownFilter(
                    'الجامعة',
                    _selectedUniversity,
                    list,
                    (v) => setState(() => _selectedUniversity = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: specializationsAsync.maybeWhen(
                  data: (list) => _dropdownFilter(
                    'التخصص',
                    _selectedSpecialization,
                    list,
                    (v) => setState(() => _selectedSpecialization = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dropdownFilter(
    String hint,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint, style: TextStyle(fontSize: 11.sp)),
          isExpanded: true,
          items: [
            const DropdownMenuItem(value: null, child: Text('الكل')),
            ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.edit_note_rounded,
            size: 60.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(msg, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final TaskModel task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInProgress = task.status == TaskStatus.inProgress;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color:
                      (task.type == TaskType.quiz ? Colors.purple : Colors.blue)
                          .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  task.type == TaskType.quiz ? 'كويز' : 'واجب',
                  style: TextStyle(
                    color: task.type == TaskType.quiz
                        ? Colors.purple
                        : Colors.blue,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'الموعد: ${DateFormat('MM/dd HH:mm').format(task.deadline)}',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            task.title,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.sp),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: Colors.grey),
              SizedBox(width: 4.w),
              Text(
                task.studentName,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              _priorityBadge(task.priority),
              const Spacer(),
              _buildTaskComm(ref, task),
              SizedBox(width: 8.w),
              SizedBox(
                height: 40.h,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!isInProgress) {
                      await ref
                          .read(taskRepositoryProvider)
                          .updateTaskStatus(task.id, TaskStatus.inProgress);
                      AppUtils.showSnackBar(context, 'تم بدء العمل على المهمة');
                    } else {
                      showDialog(
                        context: context,
                        builder: (context) => _SubmitSolutionDialog(task: task),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isInProgress
                        ? Colors.green
                        : const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(isInProgress ? 'رفع الحل الآن' : 'بدء العمل'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskComm(WidgetRef ref, TaskModel task) {
    final studentAsync = ref.watch(studentByIdProvider(task.studentId));
    return studentAsync.maybeWhen(
      data: (s) => s == null
          ? const SizedBox()
          : InkWell(
              onTap: () => AppUtils.shareToWhatsApp(
                phone: s.phone,
                message: 'مرحباً ${s.name}، بخصوص ${task.title}...',
              ),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_rounded,
                  color: Colors.green,
                  size: 18.sp,
                ),
              ),
            ),
      orElse: () => const SizedBox(),
    );
  }

  Widget _priorityBadge(TaskPriority p) {
    Color c = Colors.blue;
    String l = 'عادية';
    if (p == TaskPriority.high || p == TaskPriority.urgent) {
      c = Colors.red;
      l = 'عاجلة';
    }
    return Row(
      children: [
        Icon(Icons.flag_rounded, color: c, size: 16.sp),
        SizedBox(width: 4.w),
        Text(
          l,
          style: TextStyle(
            color: c,
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _AlertsTab extends ConsumerStatefulWidget {
  const _AlertsTab();
  @override
  ConsumerState<_AlertsTab> createState() => _AlertsTabState();
}

class _AlertsTabState extends ConsumerState<_AlertsTab>
    with SingleTickerProviderStateMixin {
  late TabController _inner;
  @override
  void initState() {
    super.initState();
    _inner = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _inner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final problems = ref.watch(recentProblemsProvider);
    return Column(
      children: [
        TabBar(
          controller: _inner,
          labelColor: Colors.blue,
          tabs: const [
            Tab(text: 'عالقة'),
            Tab(text: 'تم الرد'),
          ],
        ),
        Expanded(
          child: problems.when(
            data: (l) {
              final targeted = l
                  .where(
                    (p) =>
                        p.type == ProblemType.homework ||
                        p.type == ProblemType.quiz,
                  )
                  .toList();
              final pending = targeted
                  .where((p) => p.status == ProblemStatus.open)
                  .toList();
              final resolved = targeted
                  .where((p) => p.status == ProblemStatus.resolved)
                  .toList();
              return TabBarView(
                controller: _inner,
                children: [
                  _buildList(pending, false),
                  _buildList(resolved, true),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
        ),
      ],
    );
  }

  Widget _buildList(List<ProblemModel> list, bool handled) {
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: list.length,
      itemBuilder: (c, i) => _AlertCard(problem: list[i], isHandled: handled),
    );
  }
}

class _AlertCard extends ConsumerWidget {
  final ProblemModel problem;
  final bool isHandled;
  const _AlertCard({required this.problem, required this.isHandled});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isHandled
              ? Colors.green.withOpacity(0.1)
              : Colors.orange.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                problem.isGroupAlert
                    ? Icons.hub_rounded
                    : Icons.report_problem_rounded,
                color: isHandled
                    ? Colors.green
                    : (problem.isGroupAlert ? Colors.purple : Colors.orange),
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                problem.isGroupAlert
                    ? 'تنبيه قسم أكاديمي'
                    : (problem.type == ProblemType.homework
                          ? 'مشكلة واجب'
                          : 'مشكلة كويز'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: problem.isGroupAlert
                      ? Colors.purple
                      : Colors.blueGrey.shade800,
                ),
              ),
              if (problem.isGroupAlert) ...[
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'بث عام',
                    style: TextStyle(
                      fontSize: 8.sp,
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                AppUtils.formatRelativeTime(problem.createdAt),
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
          if (problem.isGroupAlert) ...[
            SizedBox(height: 8.h),
            Text(
              '${problem.studentUniversity} - ${problem.studentSpecialization}',
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.indigo,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          Text(
            problem.description,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          ),
          if (isHandled && problem.solution != null) ...[
            const Divider(height: 24),
            Text(
              'الإجراء المتخذ: ${problem.solution}',
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (problem.solutionBase64 != null) ...[
              SizedBox(height: 12.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppUtils.imageFromProvider(
                  problem.solutionBase64!,
                  height: 120.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
          if (!isHandled) ...[
            const Divider(height: 24),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    if (problem.isGroupAlert) {
                      showDialog(
                        context: context,
                        builder: (c) => _DepartmentDataDialog(problem: problem),
                      );
                    } else if (problem.studentId != null) {
                      showDialog(
                        context: context,
                        builder: (c) => _StudentDataPreviewDialog(
                          studentId: problem.studentId!,
                        ),
                      );
                    } else {
                      AppUtils.showSnackBar(context, 'لا يوجد معرف طالب');
                    }
                  },
                  icon: Icon(
                    problem.isGroupAlert
                        ? Icons.groups_rounded
                        : Icons.person_search_rounded,
                    color: Colors.indigo,
                    size: 18.sp,
                  ),
                  label: Text(
                    problem.isGroupAlert ? 'بيانات القسم' : 'بيانات الطالب',
                    style: TextStyle(
                      color: Colors.indigo,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _reply(context, ref),
                  icon: const Icon(Icons.reply_rounded),
                  label: const Text('حل المشكلة'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _reply(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (c) => _ProblemSolutionDialog(problem: problem),
    );
  }
}

class _ProblemSolutionDialog extends ConsumerStatefulWidget {
  final ProblemModel problem;
  final String? specificStudentId;
  const _ProblemSolutionDialog({required this.problem, this.specificStudentId});
  @override
  ConsumerState<_ProblemSolutionDialog> createState() =>
      _ProblemSolutionDialogState();
}

class _ProblemSolutionDialogState
    extends ConsumerState<_ProblemSolutionDialog> {
  final _controller = TextEditingController();
  File? _image;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 60,
    );
    if (picked != null) setState(() => _image = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('حل البلاغ وإغلاقه'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'اكتب تفاصيل الحل المتخذ...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            _image == null
                ? OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: const Text('إرفاق إثبات حل (اختياري)'),
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Image.file(
                          _image!,
                          height: 100.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 12,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.red,
                            ),
                            onPressed: () => setState(() => _image = null),
                          ),
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text('إغلاق البلاغ'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_controller.text.trim().isEmpty) {
      AppUtils.showSnackBar(context, 'يرجى كتابة تفاصيل الحل', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    try {
      String? base64;
      if (_image != null) base64 = await AppUtils.fileToBase64(_image!);
      if (widget.problem.isGroupAlert && widget.specificStudentId != null) {
        // Mark this specific student as solved in the group alert
        await ref
            .read(problemRepositoryProvider)
            .markStudentAsSolved(widget.problem.id, widget.specificStudentId!);

        // Check if ALL students are solved
        final allIds = await ref
            .read(problemRepositoryProvider)
            .getReportData(widget.problem.id);
        final solvedIds = await ref
            .read(problemRepositoryProvider)
            .getSolvedStudentIds(widget.problem.id);

        if (solvedIds.length >= allIds.length && allIds.isNotEmpty) {
          // All students solved, close the report
          await ref
              .read(problemRepositoryProvider)
              .updateProblemStatus(
                widget.problem.id,
                ProblemStatus.resolved,
                solution: 'تم حل مشاكل جميع الطلاب في القائمة',
                solutionBase64: base64,
              );
          AppUtils.showSnackBar(
            context,
            'تم حل مشاكل جميع الطلاب وإغلاق البلاغ',
          );
        } else {
          AppUtils.showSnackBar(context, 'تم تسجيل حل الطالب بنجاح');
        }
      } else {
        // Standard single student problem or group alert manual close
        await ref
            .read(problemRepositoryProvider)
            .updateProblemStatus(
              widget.problem.id,
              ProblemStatus.resolved,
              solution: _controller.text.trim(),
              solutionBase64: base64,
            );
        AppUtils.showSnackBar(context, 'تم حل البلاغ وإغلاقه بنجاح');
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      AppUtils.showSnackBar(context, 'حدث خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _RecentOperationsTab extends ConsumerWidget {
  const _RecentOperationsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(recentLogsProvider);
    return logsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const Center(child: Text('لا توجد عمليات مسجلة حديثاً'));
        }
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: logs.length,
          itemBuilder: (c, i) {
            final log = logs[i];
            return Card(
              margin: EdgeInsets.only(bottom: 8.h),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.indigo.withOpacity(0.1),
                  child: Icon(Icons.history, color: Colors.indigo, size: 18.sp),
                ),
                title: Text(
                  log.action,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
                subtitle: Text(
                  '${log.details}\n${AppUtils.formatRelativeTime(log.timestamp)}',
                  style: TextStyle(fontSize: 10.sp),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('خطأ: $e')),
    );
  }
}

class _SavedTasksTab extends ConsumerWidget {
  const _SavedTasksTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    return tasksAsync.when(
      data: (tasks) {
        // Filter: Status is inProgress
        final saved = tasks
            .where(
              (t) =>
                  t.status == TaskStatus.inProgress &&
                  (t.type == TaskType.homework || t.type == TaskType.quiz),
            )
            .toList();

        if (saved.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  size: 64.sp,
                  color: Colors.grey.withOpacity(0.3),
                ),
                SizedBox(height: 16.h),
                const Text(
                  'لا توجد واجبات محفوظة (قيد العمل)',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          itemCount: saved.length,
          itemBuilder: (c, i) => _TaskCard(task: saved[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('خطأ: $e')),
    );
  }
}

class _AIChatTab extends StatefulWidget {
  const _AIChatTab();
  @override
  State<_AIChatTab> createState() => _AIChatTabState();
}

class _AIChatTabState extends State<_AIChatTab> {
  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'content':
          'مرحباً بك! أنا مساعدك الذكي الخاص بالمنصة. كيف يمكنني مساعدتك اليوم في حل الواجبات؟',
    },
  ];
  final TextEditingController _controller = TextEditingController();

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'content': _controller.text});
      _controller.clear();
    });

    // Simulate AI response
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'role': 'ai',
            'content':
                'أنا مجرد واجهة تجريبية حالياً. سيتم ربطي بالذكاء الاصطناعي قريباً!',
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: _messages.length,
            itemBuilder: (c, i) {
              final msg = _messages[i];
              final isAi = msg['role'] == 'ai';
              return Align(
                alignment: isAi ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.only(
                    bottom: 12.h,
                    left: isAi ? 32.w : 0,
                    right: isAi ? 0 : 32.w,
                  ),
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isAi ? Colors.white : Colors.indigo,
                    borderRadius: BorderRadius.circular(12.r).copyWith(
                      bottomRight: isAi ? Radius.zero : null,
                      bottomLeft: !isAi ? Radius.zero : null,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Text(
                    msg['content']!,
                    style: TextStyle(
                      color: isAi ? Colors.black87 : Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: EdgeInsets.all(16.w),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send_rounded, color: Colors.indigo),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubmitSolutionDialog extends ConsumerStatefulWidget {
  final TaskModel task;
  const _SubmitSolutionDialog({required this.task});
  @override
  ConsumerState<_SubmitSolutionDialog> createState() =>
      _SubmitSolutionDialogState();
}

class _SubmitSolutionDialogState extends ConsumerState<_SubmitSolutionDialog> {
  final _noteController = TextEditingController();
  File? _image;
  bool _loading = false;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (picked != null) setState(() => _image = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      content: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'رفع حل لـ:',
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
            ),
            Text(
              widget.task.title,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: Colors.indigo,
              ),
            ),
            Text(
              'الطالب: ${widget.task.studentName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 40),
            Text(
              'صورة إثبات الحل (كاميرا)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
            ),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: Colors.grey.shade300),
                  image: _image != null
                      ? DecorationImage(
                          image: FileImage(_image!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _image == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.grey,
                            size: 40.sp,
                          ),
                          Text(
                            'التقط صورة',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
            SizedBox(height: 24.h),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'ملاحظات الحل',
                hintText: 'اكتب ملاحظاتك هنا...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ),
            SizedBox(height: 32.h),
            SizedBox(
              width: double.infinity,
              height: 55.h,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('تأكيد وإرسال الحل النهائي'),
              ),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Center(child: Text('إلغاء')),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() async {
    setState(() => _loading = true);
    try {
      String? base64Image;
      if (_image != null) {
        base64Image = await ref
            .read(taskRepositoryProvider)
            .uploadTaskFile(_image!, widget.task.id);
      }
      await ref
          .read(taskRepositoryProvider)
          .completeTask(
            widget.task.id,
            solutionNote: _noteController.text.trim(),
            solutionImage: base64Image,
          );

      // Auto-resolve corresponding department alert if exists
      if (widget.task.studentUniversity != null &&
          widget.task.studentSpecialization != null) {
        final problems = ref.read(recentProblemsProvider).value ?? [];
        final deptAlert = problems.firstWhere(
          (p) =>
              p.isGroupAlert &&
              p.status == ProblemStatus.open &&
              p.studentUniversity == widget.task.studentUniversity &&
              p.studentSpecialization == widget.task.studentSpecialization &&
              (p.type == ProblemType.homework || p.type == ProblemType.quiz),
          orElse: () => widget.task.type == TaskType.homework
              ? ProblemModel(
                  id: 'dummy',
                  reportedBy: '',
                  type: ProblemType.homework,
                  description: '',
                  status: ProblemStatus.closed,
                  priority: ProblemPriority.low,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                )
              : ProblemModel(
                  id: 'dummy',
                  reportedBy: '',
                  type: ProblemType.quiz,
                  description: '',
                  status: ProblemStatus.closed,
                  priority: ProblemPriority.low,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
        );

        if (deptAlert.id != 'dummy') {
          await ref
              .read(problemRepositoryProvider)
              .markStudentAsSolved(deptAlert.id, widget.task.studentId);

          // Check if all are solved to close the problem
          final allIds = await ref
              .read(problemRepositoryProvider)
              .getReportData(deptAlert.id);
          final solvedIds = await ref
              .read(problemRepositoryProvider)
              .getSolvedStudentIds(deptAlert.id);

          if (solvedIds.length >= allIds.length && allIds.isNotEmpty) {
            await ref
                .read(problemRepositoryProvider)
                .updateProblemStatus(
                  deptAlert.id,
                  ProblemStatus.resolved,
                  solution: 'تم إنجاز جميع واجبات القسم المحررة في البلاغ',
                );
          }
        }
      }
      final user = ref.read(authControllerProvider).value;
      if (user != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: user.id,
              actorName: user.name,
              action: 'Homework Completed',
              details:
                  'Solved: ${widget.task.title} for ${widget.task.studentName}',
            );
      }
      if (mounted) {
        AppUtils.showSnackBar(context, 'تم رفع الحل بنجاح ✨');
        Navigator.pop(context);
        ref.read(selectedTaskForSolutionProvider.notifier).state = null;
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'حدث خطأ: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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

class _StudentDataPreviewDialog extends ConsumerWidget {
  final String studentId;
  const _StudentDataPreviewDialog({required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentByIdProvider(studentId));
    return AlertDialog(
      title: const Text('بيانات الطالب'),
      content: studentAsync.when(
        data: (student) {
          if (student == null) return const Text('الطالب غير موجود');
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dataRow(context, 'الاسم', student.name),
                _dataRow(context, 'الجامعة', student.university),
                _dataRow(context, 'التخصص', student.specialization),
                _dataRow(context, 'اسم المستخدم', student.platformUsername),
                _dataRow(context, 'كلمة المرور', student.platformPassword),
                _dataRow(
                  context,
                  'رابط المنصة',
                  student.platformUrl ?? 'لا يوجد',
                ),
              ],
            ),
          );
        },
        loading: () => const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, s) => Text('خطأ: $e'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }

  Widget _dataRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              AppUtils.showSnackBar(context, 'تم نسخ $label');
            },
          ),
        ],
      ),
    );
  }
}

class _DepartmentDataDialog extends ConsumerWidget {
  final ProblemModel problem;
  const _DepartmentDataDialog({required this.problem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allStudentsAsync = ref.watch(studentsListProvider(''));

    return AlertDialog(
      title: Text(
        'بيانات قسم: ${problem.studentUniversity} - ${problem.studentSpecialization}',
        style: TextStyle(fontSize: 14.sp),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: allStudentsAsync.when(
          data: (students) {
            final filtered = students
                .where(
                  (s) =>
                      s.university == problem.studentUniversity &&
                      s.specialization == problem.studentSpecialization,
                )
                .toList();

            if (filtered.isEmpty)
              return const Text('لا يوجد طلاب في هذا القسم');

            return ListView.separated(
              shrinkWrap: true,
              itemCount: filtered.length,
              separatorBuilder: (c, i) => const Divider(),
              itemBuilder: (c, i) {
                final s = filtered[i];
                return ExpansionTile(
                  title: Text(
                    s.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                  ),
                  subtitle: Text(
                    'اسم المستخدم: ${s.platformUsername}',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                  ),
                  trailing: TextButton.icon(
                    icon: Icon(Icons.check_circle_outline, size: 16.sp),
                    label: Text(
                      'حل المشكلة',
                      style: TextStyle(fontSize: 10.sp),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (c) => _ProblemSolutionDialog(
                          problem: problem,
                          specificStudentId: s.id,
                        ),
                      );
                    },
                  ),
                  children: [
                    _dataRow(context, 'الاسم', s.name),
                    _dataRow(context, 'اسم المستخدم', s.platformUsername),
                    _dataRow(context, 'كلمة المرور', s.platformPassword),
                    _dataRow(
                      context,
                      'رابط المنصة',
                      s.platformUrl ?? 'لا يوجد',
                    ),
                  ],
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => Text('خطأ: $e'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }

  Widget _dataRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  '$label: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                    color: Colors.black87,
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(fontSize: 12.sp, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              AppUtils.showSnackBar(context, 'تم نسخ $label');
            },
            child: Icon(Icons.copy, size: 14.sp, color: Colors.blue),
          ),
        ],
      ),
    );
  }
}

class _StudentManagementTab extends ConsumerStatefulWidget {
  const _StudentManagementTab();
  @override
  ConsumerState<_StudentManagementTab> createState() =>
      _StudentManagementTabState();
}

class _StudentManagementTabState extends ConsumerState<_StudentManagementTab> {
  String _search = '';
  String? _university;
  String? _specialization;

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsListProvider(''));
    final uniAsync = ref.watch(universitiesProvider);
    final specAsync = ref.watch(specializationsProvider);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          color: Colors.white,
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'بحث باسم الطالب...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.indigo,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: uniAsync.maybeWhen(
                      data: (l) => _dropdown(
                        'الجامعة',
                        _university,
                        l,
                        (v) => setState(() => _university = v),
                      ),
                      orElse: () => const SizedBox(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: specAsync.maybeWhen(
                      data: (l) => _dropdown(
                        'التخصص',
                        _specialization,
                        l,
                        (v) => setState(() => _specialization = v),
                      ),
                      orElse: () => const SizedBox(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: studentsAsync.when(
            data: (list) {
              final filtered = list.where((s) {
                final matchName = s.name.toLowerCase().contains(
                  _search.toLowerCase(),
                );
                final matchUni =
                    _university == null || s.university == _university;
                final matchSpec =
                    _specialization == null ||
                    s.specialization == _specialization;
                return matchName && matchUni && matchSpec;
              }).toList();

              if (filtered.isEmpty) {
                return const Center(child: Text('لا توجد نتائج'));
              }

              return ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: filtered.length,
                itemBuilder: (c, i) => _StudentMngCard(student: filtered[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _dropdown(
    String hint,
    String? val,
    List<String> items,
    Function(String?) ch,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: val,
          hint: Text(hint, style: TextStyle(fontSize: 12.sp)),
          isExpanded: true,
          items: [
            const DropdownMenuItem(value: null, child: Text('الكل')),
            ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
          ],
          onChanged: ch,
        ),
      ),
    );
  }
}

class _StudentMngCard extends ConsumerWidget {
  final StudentModel student;
  const _StudentMngCard({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          builder: (c) => _StudentCredentialsDialog(student: student),
        ),
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.indigo.withOpacity(0.1),
                child: Text(
                  student.name[0],
                  style: const TextStyle(color: Colors.indigo),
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
                      '${student.university} - ${student.specialization}',
                      style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _report(context, ref),
                icon: const Icon(
                  Icons.report_problem_outlined,
                  color: Colors.red,
                ),
                tooltip: 'إرسال بلاغ بيانات',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _report(BuildContext context, WidgetRef ref) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إرسال بلاغ (بيانات خطأ)'),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'صف الخطأ في البيانات...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (c.text.isEmpty) return;
              final user = ref.read(authControllerProvider).value;
              if (user == null) return;
              // ignore: use_build_context_synchronously
              Navigator.pop(ctx);

              final problem = ProblemModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                studentId: student.id,
                reportedBy: user.id,
                isGroupAlert: false,
                type: ProblemType.dataCorrection,
                description: c.text,
                status: ProblemStatus.open,
                priority: ProblemPriority.medium,
                studentUniversity: student.university,
                studentSpecialization: student.specialization,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );

              // Assuming problemRepositoryProvider is available and has reportProblem
              await ref.read(problemRepositoryProvider).reportProblem(problem);
              // ignore: use_build_context_synchronously
              AppUtils.showSnackBar(context, 'تم إرسال البلاغ');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }
}

class _StudentCredentialsDialog extends StatelessWidget {
  final StudentModel student;
  const _StudentCredentialsDialog({required this.student});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.vpn_key_rounded, color: Colors.indigo),
          SizedBox(width: 8.w),
          const Text('بيانات الدخول'),
        ],
      ),
      contentPadding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 24.h),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _copyableField(
            context,
            'اسم المستخدم',
            student.platformUsername,
            Icons.person_rounded,
          ),
          SizedBox(height: 12.h),
          _copyableField(
            context,
            'كلمة المرور',
            student.platformPassword,
            Icons.lock_rounded,
          ),
          const Divider(height: 32),
          if (student.platformUrl != null)
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () => AppUtils.launchURL(student.platformUrl!),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('الدخول إلى المنصة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }

  Widget _copyableField(
    BuildContext context,
    String label,
    String? value,
    IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                ),
                Text(
                  value ?? '-',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          if (value != null && value.isNotEmpty)
            SizedBox(
              height: 32.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  AppUtils.showSnackBar(context, 'تم نسخ $label');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo.withOpacity(0.1),
                  foregroundColor: Colors.indigo,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: const Text('نسخ', style: TextStyle(fontSize: 12)),
              ),
            ),
        ],
      ),
    );
  }
}
