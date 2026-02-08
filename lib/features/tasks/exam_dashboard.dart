import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';
import '../chat/staff_chat_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/motivational_utils.dart';
import '../../core/utils/app_utils.dart';
import '../staff/widgets/staff_attendance_widget.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import '../staff/widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';
import '../../models/problem_model.dart';

final activeExamTabProvider = StateProvider<int>((ref) => 0);
final selectedExamForSolutionProvider = StateProvider<TaskModel?>(
  (ref) => null,
);

class ExamDashboard extends ConsumerStatefulWidget {
  const ExamDashboard({super.key});

  @override
  ConsumerState<ExamDashboard> createState() => _ExamDashboardState();
}

class _ExamDashboardState extends ConsumerState<ExamDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
    final user = ref.watch(authControllerProvider).value;
    final currentTab = ref.watch(activeExamTabProvider);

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
                _buildSliverHeader(context, user, innerBoxIsScrolled),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                const SliverToBoxAdapter(child: _RealTimeStats()),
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
                          labelColor: const Color(0xFF991B1B),
                          unselectedLabelColor: const Color(0xFF94A3B8),
                          indicatorColor: const Color(0xFF991B1B),
                          indicatorWeight: 4,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.sp,
                          ),
                          onTap: (index) =>
                              ref.read(activeExamTabProvider.notifier).state =
                                  index,
                          tabs: const [
                            Tab(text: 'قاعة العمليات'),
                            Tab(text: 'مشكلات الاختبارات'),
                            Tab(text: 'بيانات الدخول'),
                            Tab(text: 'توثيق الإنجاز'),
                            Tab(text: 'الأرشيف'),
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
                _ExamRequestsTab(),
                _AlertsTab(),
                _ExamCredentialsTab(),
                _RecentOperationsTab(),
                _SavedTasksTab(),
              ],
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

  Widget _buildSliverHeader(
    BuildContext context,
    UserModel? user,
    bool innerBoxIsScrolled,
  ) {
    return SliverAppBar(
      expandedHeight: 180.h,
      pinned: true,
      backgroundColor: const Color(0xFF7F1D1D),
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
              colors: [Color(0xFF991B1B), Color(0xFF450A0A)],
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
                  MotivationalUtils.getMotivationalMessage(UserRole.exam),
                  style: TextStyle(
                    color: Colors.redAccent.shade100,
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

class _RealTimeStats extends ConsumerWidget {
  const _RealTimeStats();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(tasksByTypeProvider({'type': 'exam'}));

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              'نشط',
              examsAsync.maybeWhen(
                data: (l) =>
                    '${l.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).length}',
                orElse: () => '0',
              ),
              Icons.timer,
              Colors.orange,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _statCard(
              'منجز',
              examsAsync.maybeWhen(
                data: (l) =>
                    '${l.where((t) => t.status == TaskStatus.completed).length}',
                orElse: () => '0',
              ),
              Icons.check_circle,
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String val, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                val,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1E293B),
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
        ],
      ),
    );
  }
}

class _ExamRequestsTab extends ConsumerStatefulWidget {
  const _ExamRequestsTab();
  @override
  ConsumerState<_ExamRequestsTab> createState() => _ExamRequestsTabState();
}

class _ExamRequestsTabState extends ConsumerState<_ExamRequestsTab> {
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
                final isExam = t.type == TaskType.exam;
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

                return isExam &&
                    isPending &&
                    matchesSearch &&
                    matchesUni &&
                    matchesSpec;
              }).toList();

              if (targeted.isEmpty) {
                return _buildEmptyState('لا توجد اختبارات مطابقة حالياً');
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                itemCount: targeted.length,
                itemBuilder: (c, i) => _TaskTile(task: targeted[i]),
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
              hintText: 'البحث عن اختبار أو طالب...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF991B1B),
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
            Icons.assignment_turned_in_rounded,
            size: 64.sp,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          SizedBox(height: 16.h),
          Text(
            msg,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  final TaskModel task;
  const _TaskTile({required this.task});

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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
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
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'اختبار نهائي',
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'بدء: ${DateFormat('HH:mm').format(task.deadline)}',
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
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: Colors.blue),
              SizedBox(width: 4.w),
              Text(
                task.studentName,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.blue.shade900,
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
              ElevatedButton(
                onPressed: () async {
                  if (!isInProgress) {
                    await ref
                        .read(taskRepositoryProvider)
                        .updateTaskStatus(task.id, TaskStatus.inProgress);
                    AppUtils.showSnackBar(
                      context,
                      'تم دخول قاعة الاختبار بنجاح',
                    );
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) => _SubmitExamDialog(task: task),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isInProgress
                      ? Colors.green
                      : const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                ),
                child: Text(isInProgress ? 'رفع النتيجة' : 'دخول الاختبار'),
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
                message: 'مرحباً ${s.name}، بخصوص اختبارك ${task.title}...',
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
    Color c = Colors.orange;
    String l = 'عادي';
    if (p == TaskPriority.high || p == TaskPriority.urgent) {
      c = Colors.red;
      l = 'عاجل جداً';
    }
    return Row(
      children: [
        Icon(Icons.flash_on_rounded, color: c, size: 16.sp),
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
          labelColor: const Color(0xFF991B1B),
          tabs: const [
            Tab(text: 'عالقة'),
            Tab(text: 'تم الرد'),
          ],
        ),
        Expanded(
          child: problems.when(
            data: (l) {
              final targeted = l
                  .where((p) => p.type == ProblemType.exam)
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
              ? Colors.green.withValues(alpha: 0.1)
              : Colors.red.withValues(alpha: 0.1),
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
                    : (problem.isGroupAlert ? Colors.purple : Colors.red),
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                problem.isGroupAlert ? 'تنبيه قسم أكاديمي' : 'مشكلة اختبار',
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
                color: Colors.red.shade900,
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
                    }
                  },
                  icon: Icon(
                    problem.isGroupAlert
                        ? Icons.groups_rounded
                        : Icons.person_search_rounded,
                    color: Colors.red.shade900,
                    size: 18.sp,
                  ),
                  label: Text(
                    problem.isGroupAlert ? 'بيانات القسم' : 'بيانات الطالب',
                    style: TextStyle(
                      color: Colors.red.shade900,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (c) => _ProblemSolutionDialog(problem: problem),
                  ),
                  icon: const Icon(Icons.reply_rounded, color: Colors.green),
                  label: const Text(
                    'حل المشكلة',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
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
        await ref
            .read(problemRepositoryProvider)
            .markStudentAsSolved(widget.problem.id, widget.specificStudentId!);

        final allIds = await ref
            .read(problemRepositoryProvider)
            .getReportData(widget.problem.id);
        final solvedIds = await ref
            .read(problemRepositoryProvider)
            .getSolvedStudentIds(widget.problem.id);

        if (solvedIds.length >= allIds.length && allIds.isNotEmpty) {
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
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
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
      padding: EdgeInsets.symmetric(vertical: 4.h),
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
                  trailing: TextButton.icon(
                    icon: Icon(Icons.check_circle_outline, size: 16.sp),
                    label: Text(
                      'حل المشكلة',
                      style: TextStyle(fontSize: 10.sp),
                    ),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (c) => _ProblemSolutionDialog(
                        problem: problem,
                        specificStudentId: s.id,
                      ),
                    ),
                  ),
                  children: [
                    _dataRow(context, 'اسم المستخدم', s.platformUsername),
                    _dataRow(context, 'كلمة المرور', s.platformPassword),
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
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.copy, size: 16),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value));
          AppUtils.showSnackBar(context, 'تم نسخ $label');
        },
      ),
    );
  }
}

class _ExamCredentialsTab extends ConsumerWidget {
  const _ExamCredentialsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(tasksByTypeProvider({'type': 'exam'}));
    return exams.when(
      data: (l) {
        final active = l
            .where((t) => t.status == TaskStatus.inProgress)
            .toList();
        if (active.isEmpty)
          return const Center(
            child: Text('لا توجد اختبارات جارية لعرض بياناتها'),
          );

        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: active.length,
          itemBuilder: (c, i) {
            final stAsync = ref.watch(studentByIdProvider(active[i].studentId));
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: stAsync.when(
                data: (st) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active[i].studentName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    _credRow(
                      Icons.link_rounded,
                      'منصة الجامعة',
                      st?.platformUrl ?? 'غير متوفر',
                      isLink: true,
                    ),
                    _credRow(
                      Icons.person_pin_rounded,
                      'المستخدم',
                      st?.platformUsername ?? '',
                    ),
                    _credRow(
                      Icons.vpn_key_rounded,
                      'كلمة المرور',
                      st?.platformPassword ?? '',
                    ),
                  ],
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('خطأ في تحميل البيانات'),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('$e'),
    );
  }

  Widget _credRow(
    IconData icon,
    String label,
    String value, {
    bool isLink = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: Colors.red.shade900),
          SizedBox(width: 8.w),
          Text(
            '$label: ',
            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: isLink ? Colors.blue : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(
              isLink ? Icons.open_in_new_rounded : Icons.copy_rounded,
              size: 14.sp,
            ),
            onPressed: () {
              if (isLink) {
                AppUtils.launchURL(value);
              } else {
                Clipboard.setData(ClipboardData(text: value));
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SubmitExamDialog extends ConsumerStatefulWidget {
  final TaskModel task;
  const _SubmitExamDialog({required this.task});
  @override
  ConsumerState<_SubmitExamDialog> createState() => _SubmitExamDialogState();
}

class _SubmitExamDialogState extends ConsumerState<_SubmitExamDialog> {
  final _scoreController = TextEditingController();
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
              'تسجيل نتيجة لـ:',
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
            ),
            Text(
              widget.task.title,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: Colors.red.shade900,
              ),
            ),
            Text(
              'الطالب: ${widget.task.studentName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 40),
            Text(
              'صورة إثبات الدرجة',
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
              controller: _scoreController,
              decoration: InputDecoration(
                labelText: 'الدرجة المحققة',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'ملاحظات',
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
                  backgroundColor: Colors.red.shade900,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('تأكيد وإغلاق الاختبار'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() async {
    setState(() => _loading = true);
    try {
      String? base64;
      if (_image != null)
        base64 = await ref
            .read(taskRepositoryProvider)
            .uploadTaskFile(_image!, widget.task.id);
      await ref
          .read(taskRepositoryProvider)
          .completeTask(
            widget.task.id,
            solutionNote:
                'الدرجة: ${_scoreController.text} | ${_noteController.text}',
            solutionImage: base64,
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
              p.type == ProblemType.exam,
          orElse: () => ProblemModel(
            id: 'dummy',
            reportedBy: '',
            type: ProblemType.exam,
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
                  solution: 'تم إنجاز جميع اختبارات القسم المحررة في البلاغ',
                );
          }
        }
      }

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم رفع النتيجة بنجاح ✨');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

class _RecentOperationsTab extends ConsumerWidget {
  const _RecentOperationsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(recentLogsProvider);
    return logsAsync.when(
      data: (logs) => ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: logs.length,
        itemBuilder: (c, i) => Card(
          margin: EdgeInsets.only(bottom: 8.h),
          child: ListTile(
            leading: const Icon(Icons.history, color: Colors.red),
            title: Text(
              logs[i].action,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${logs[i].details}\n${AppUtils.formatRelativeTime(logs[i].timestamp)}',
            ),
            isThreeLine: true,
          ),
        ),
      ),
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
        final saved = tasks
            .where(
              (t) =>
                  t.status == TaskStatus.inProgress && t.type == TaskType.exam,
            )
            .toList();
        if (saved.isEmpty)
          return const Center(child: Text('لا توجد اختبارات جارية حالياً'));
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: saved.length,
          itemBuilder: (c, i) => _TaskTile(task: saved[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('خطأ: $e')),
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
