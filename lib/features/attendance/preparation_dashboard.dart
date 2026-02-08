import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/motivational_utils.dart';
import '../../core/utils/app_utils.dart';
import '../../models/student_model.dart';
import '../../models/attendance_model.dart';
import '../chat/staff_chat_screen.dart';

import '../../features/lectures/lecture_links_review_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../staff/widgets/staff_attendance_widget.dart';
import '../../models/problem_model.dart';
import 'attendance_upload_dialog.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../staff/widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';

final preparationTabIndexProvider = StateProvider<int>((ref) => 0);

class PreparationDashboard extends ConsumerStatefulWidget {
  const PreparationDashboard({super.key});

  @override
  ConsumerState<PreparationDashboard> createState() =>
      _PreparationDashboardState();
}

class _PreparationDashboardState extends ConsumerState<PreparationDashboard>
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
    final currentTab = ref.watch(preparationTabIndexProvider);
    if (_tabController.index != currentTab)
      _tabController.animateTo(currentTab);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(user, innerBoxIsScrolled),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                SliverToBoxAdapter(child: _buildPreparationSummary(ref)),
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
                          onTap: (i) =>
                              ref
                                      .read(
                                        preparationTabIndexProvider.notifier,
                                      )
                                      .state =
                                  i,
                          labelColor: const Color(0xFF3B82F6),
                          unselectedLabelColor: const Color(0xFF64748B),
                          indicatorColor: const Color(0xFF3B82F6),
                          indicatorWeight: 3,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.sp,
                          ),
                          tabs: const [
                            Tab(text: 'التحضير اليومي'),
                            Tab(text: 'إرسال تنبيه'),
                            Tab(text: 'بلاغات التحضير'),
                            Tab(text: 'روابط المحاضرات'),
                            Tab(text: 'سجل الحضور'),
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
                _AttendanceTab(),
                _SendHomeworkAlertTab(),
                _AlertsTab(),
                LectureLinksReviewScreen(),
                _ReportsTab(),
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

  Widget _buildPremiumHeader(dynamic user, bool innerBoxIsScrolled) {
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
              colors: [Color(0xFF3B82F6), Color(0xFF1E3A8A)],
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
                  MotivationalUtils.getMotivationalMessage(
                    UserRole.preparation,
                  ),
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

  Widget _buildPreparationSummary(WidgetRef ref) {
    final attendance = ref.watch(dailyAttendanceProvider(AppUtils.saudiNow));
    return attendance.maybeWhen(
      data: (list) => Padding(
        padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
        child: Row(
          children: [
            Expanded(
              child: _statCard(
                'تم تحضيرهم',
                '${list.length}',
                Colors.green,
                Icons.person_search_rounded,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _statCard(
                'بلاغات عالقة',
                '3',
                Colors.orange,
                Icons.warning_amber_rounded,
              ),
            ),
          ],
        ),
      ),
      orElse: () => const SizedBox(),
    );
  }

  Widget _statCard(String label, String val, Color c, IconData i) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(i, color: c, size: 20.sp),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                val,
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceTab extends ConsumerStatefulWidget {
  const _AttendanceTab();
  @override
  ConsumerState<_AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends ConsumerState<_AttendanceTab> {
  String query = '';
  String? _selectedUniversity;
  String? _selectedSpecialization;
  String? _selectedBatch;
  String _sortBy = 'name_asc'; // name_asc, university_asc, spec_asc

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsListProvider(query));
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);
    final batchesAsync = ref.watch(batchesProvider);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 12.h),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => query = v),
                      decoration: InputDecoration(
                        hintText: 'البحث عن طالب للتحضير...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF3B82F6),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 0.h),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.sort_rounded,
                        color: Color(0xFF3B82F6),
                      ),
                      onSelected: (v) => setState(() => _sortBy = v),
                      itemBuilder: (c) => [
                        const PopupMenuItem(
                          value: 'name_asc',
                          child: Text('الاسم'),
                        ),
                        const PopupMenuItem(
                          value: 'university_asc',
                          child: Text('الجامعة'),
                        ),
                        const PopupMenuItem(
                          value: 'spec_asc',
                          child: Text('التخصص'),
                        ),
                        const PopupMenuItem(
                          value: 'batch_asc',
                          child: Text('الدفعة'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: universitiesAsync.maybeWhen(
                      data: (list) => _buildFilterDropdown(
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
                      data: (list) => _buildFilterDropdown(
                        'التخصص',
                        _selectedSpecialization,
                        list,
                        (v) => setState(() => _selectedSpecialization = v),
                      ),
                      orElse: () => const SizedBox(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: batchesAsync.maybeWhen(
                      data: (list) => _buildFilterDropdown(
                        'الدفعة',
                        _selectedBatch,
                        list,
                        (v) => setState(() => _selectedBatch = v),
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
              var filtered = list.where((s) {
                if (_selectedUniversity != null &&
                    s.university != _selectedUniversity)
                  return false;
                if (_selectedSpecialization != null &&
                    s.specialization != _selectedSpecialization)
                  return false;
                if (_selectedBatch != null && s.batch != _selectedBatch)
                  return false;
                return true;
              }).toList();

              // SORTING
              switch (_sortBy) {
                case 'name_asc':
                  filtered.sort((a, b) => a.name.compareTo(b.name));
                  break;
                case 'university_asc':
                  filtered.sort((a, b) => a.university.compareTo(b.university));
                  break;
                case 'spec_asc':
                  filtered.sort(
                    (a, b) => a.specialization.compareTo(b.specialization),
                  );
                  break;
                case 'batch_asc':
                  filtered.sort(
                    (a, b) => (a.batch ?? '').compareTo(b.batch ?? ''),
                  );
                  break;
              }

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'لا يوجد طلاب مطابقين للبحث',
                    style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.only(bottom: 24.h),
                itemCount: filtered.length,
                itemBuilder: (c, i) =>
                    _StudentAttendanceTile(student: filtered[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown(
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
}

class _StudentAttendanceTile extends ConsumerWidget {
  final StudentModel student;
  const _StudentAttendanceTile({required this.student});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAttendance = ref.watch(
      dailyAttendanceProvider(AppUtils.saudiNow),
    );

    return todayAttendance.when(
      data: (list) {
        final attendance = list
            .where((a) => a.studentId == student.id)
            .firstOrNull;
        final isPresent = attendance?.status == AttendanceStatus.present;

        return Container(
          margin: EdgeInsets.only(bottom: 12.h, left: 24.w, right: 24.w),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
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
                backgroundColor: isPresent
                    ? Colors.green.shade50
                    : Colors.blue.shade50,
                child: Text(
                  student.name[0],
                  style: TextStyle(
                    color: isPresent ? Colors.green : Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                      ),
                    ),
                    Text(
                      '${student.university} • ${student.specialization}${student.batch != null ? ' • ${student.batch}' : ''}',
                      style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (isPresent)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 14,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'تم التحضير',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _commButton(
                      Icons.chat_bubble_rounded,
                      Colors.green,
                      () => AppUtils.shareToWhatsApp(
                        phone: student.phone,
                        message:
                            'مرحباً ${student.name}، ننتظر دخولك للمحاضرة الآن',
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _commButton(
                      Icons.call_rounded,
                      Colors.blue,
                      () => AppUtils.makePhoneCall(student.phone),
                    ),
                    SizedBox(width: 8.w),
                    ElevatedButton(
                      onPressed: () => _openAttendanceDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: const Text('تحضير وإرسال'),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _commButton(IconData i, Color c, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(i, color: c, size: 18.sp),
      ),
    );
  }

  void _openAttendanceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AttendanceUploadDialog(
        studentId: student.id,
        studentName: student.name,
      ),
    );
  }
}

class _AlertsTab extends ConsumerWidget {
  const _AlertsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);

    return problems.when(
      data: (list) {
        final attendanceAlerts = list
            .where(
              (p) =>
                  p.status == ProblemStatus.open &&
                  (p.type == ProblemType.attendance ||
                      p.type == ProblemType.noAttendanceToday ||
                      p.type == ProblemType.lowAttendance),
            )
            .toList();

        if (attendanceAlerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.thumb_up_alt_rounded,
                  size: 60.sp,
                  color: Colors.green.withValues(alpha: 0.2),
                ),
                SizedBox(height: 16.h),
                const Text(
                  'لا توجد بلاغات حضور عالقة',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: attendanceAlerts.length,
          itemBuilder: (c, i) =>
              _AttendanceAlertCard(problem: attendanceAlerts[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }
}

class _AttendanceAlertCard extends ConsumerWidget {
  final ProblemModel problem;
  const _AttendanceAlertCard({required this.problem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
        border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  problem.type.arabicName,
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                AppUtils.formatRelativeTime(problem.createdAt),
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            problem.description,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _resolveAttendanceAlert(context, ref),
                  icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                  label: const Text('حل البلاغ وإرفاق إثبات'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _resolveAttendanceAlert(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera, // Preferred for live attendance
      imageQuality: 60,
    );

    if (image == null || problem.studentId == null) return;

    try {
      final base64Image = await AppUtils.fileToBase64(File(image.path));
      final currentUser = ref.read(authControllerProvider).value;

      // 1. Create Attendance Record (so it shows in Gallery & Today's Attendance)
      final attendance = AttendanceModel(
        id: const Uuid().v4(),
        studentId: problem.studentId!,
        employeeId: currentUser?.id ?? 'system',
        date: AppUtils.saudiNow,
        status: AttendanceStatus.present,
        imageUrl: base64Image,
        notes: 'تم التحضير بناءً على بلاغ: ${problem.id}',
        createdAt: AppUtils.saudiNow,
      );

      await ref.read(attendanceRepositoryProvider).recordAttendance(attendance);

      // 2. Resolve the Problem/Alert
      await ref
          .read(problemRepositoryProvider)
          .updateProblemStatus(
            problem.id,
            ProblemStatus.resolved,
            solution: 'تم التحقق من الحضور وإرفاق الإثبات وتعديل السجل اليومي.',
            solutionBase64: base64Image,
          );

      if (context.mounted) {
        AppUtils.showSnackBar(context, 'تم معالجة بلاغ التحضير بنجاح ✅');
      }
    } catch (e) {
      if (context.mounted) {
        AppUtils.showSnackBar(
          context,
          'خطأ في معالجة البلاغ: $e',
          isError: true,
        );
      }
    }
  }
}

class _ReportsTab extends ConsumerStatefulWidget {
  const _ReportsTab();
  @override
  ConsumerState<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends ConsumerState<_ReportsTab> {
  DateTime _selectedDate = AppUtils.saudiNow;
  String _searchQuery = '';
  String? _selectedUniversity;
  String? _selectedSpecialization;

  @override
  Widget build(BuildContext context) {
    final attendanceAsync = ref.watch(dailyAttendanceProvider(_selectedDate));
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);
    final students = ref.watch(studentsListProvider('')).value ?? [];

    return Column(
      children: [
        _buildDatePicker(),
        _buildLogFilters(universitiesAsync, specializationsAsync),
        Expanded(
          child: attendanceAsync.when(
            data: (list) {
              final filtered = list.where((a) {
                final s = students
                    .where((student) => student.id == a.studentId)
                    .firstOrNull;
                if (s == null) return false;

                // Search
                if (_searchQuery.isNotEmpty) {
                  final match =
                      s.name.contains(_searchQuery) ||
                      s.university.contains(_searchQuery);
                  if (!match) return false;
                }

                // Filters
                if (_selectedUniversity != null &&
                    s.university != _selectedUniversity)
                  return false;
                if (_selectedSpecialization != null &&
                    s.specialization != _selectedSpecialization)
                  return false;

                return true;
              }).toList();

              if (filtered.isEmpty) {
                return _buildEmptyLog();
              }

              return Column(
                children: [
                  _buildLogSummary(filtered),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      itemCount: filtered.length,
                      itemBuilder: (c, i) =>
                          _AttendanceReportTile(attendance: filtered[i]),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ),
      ],
    );
  }

  Widget _buildLogSummary(List<AttendanceModel> list) {
    final distinctUnis = list
        .map((e) {
          final s = ref
              .read(studentsListProvider(''))
              .value
              ?.where((s) => s.id == e.studentId)
              .firstOrNull;
          return s?.university;
        })
        .whereType<String>()
        .toSet()
        .length;

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
      child: Row(
        children: [
          _miniStat('تم تحضيرهم', '${list.length}', Colors.green),
          SizedBox(width: 12.w),
          _miniStat('الجامعات', '$distinctUnis', Colors.blue),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String val, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Text(
            val,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(fontSize: 10.sp, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildLogFilters(
    AsyncValue<List<String>> universitiesAsync,
    AsyncValue<List<String>> specializationsAsync,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'البحث في سجل اليوم...',
              prefixIcon: const Icon(Icons.search, color: Colors.blue),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _dropdownFilter(
                  'الجامعة',
                  _selectedUniversity,
                  universitiesAsync.value ?? [],
                  (v) => setState(() => _selectedUniversity = v),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _dropdownFilter(
                  'التخصص',
                  _selectedSpecialization,
                  specializationsAsync.value ?? [],
                  (v) => setState(() => _selectedSpecialization = v),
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
        borderRadius: BorderRadius.circular(10.r),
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

  Widget _buildEmptyLog() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 48.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(
            'لا يوجد سجلات مطابقة',
            style: TextStyle(color: Colors.grey, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      margin: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 16.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.blue.shade600,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded, color: Colors.white),
          SizedBox(width: 12.w),
          Text(
            'تاريخ السجل: ${AppUtils.formatDate(_selectedDate)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2024),
                lastDate: AppUtils.saudiNow,
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
            child: const Text(
              'تغيير التاريخ',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceReportTile extends ConsumerWidget {
  final AttendanceModel attendance;
  const _AttendanceReportTile({required this.attendance});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentByIdProvider(attendance.studentId));

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: studentAsync.when(
          data: (s) => Text(
            s?.name ?? 'طالب غير معروف',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          loading: () => const Text('جارِ التحميل...'),
          error: (_, __) => const Text('خطأ في تحميل الاسم'),
        ),
        subtitle: Text(
          'وقت التحضير: ${DateFormat('HH:mm').format(attendance.createdAt)}',
        ),
        leading: attendance.imageUrl != null
            ? GestureDetector(
                onTap: () => _showFullImage(context),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: AppUtils.imageFromProvider(
                    attendance.imageUrl!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : CircleAvatar(
                backgroundColor: Colors.grey.shade100,
                child: const Icon(Icons.person, color: Colors.grey),
              ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            'حاضر',
            style: TextStyle(
              color: Colors.green,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: AppUtils.imageFromProvider(attendance.imageUrl!),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(c),
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ],
            ),
          ],
        ),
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

class _SendHomeworkAlertTab extends ConsumerStatefulWidget {
  const _SendHomeworkAlertTab();
  @override
  ConsumerState<_SendHomeworkAlertTab> createState() =>
      _SendHomeworkAlertTabState();
}

class _SendHomeworkAlertTabState extends ConsumerState<_SendHomeworkAlertTab> {
  StudentModel? _selectedStudent;
  String? _selectedUniversity;
  String? _selectedSpecialization;
  bool _isGroupAlert = true;

  ProblemType _selectedType = ProblemType.homework;
  final _descController = TextEditingController();
  bool _isSending = false;
  String _studentQuery = '';

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsListProvider(_studentQuery));
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBox(
            'أرسل تنبيه لموظف الواجبات في حال وجود تكليف جديد للطالب',
          ),
          SizedBox(height: 24.h),

          _buildAlertScopeToggle(),
          SizedBox(height: 24.h),

          _isGroupAlert
              ? _buildGroupSelection(universitiesAsync, specializationsAsync)
              : _buildIndividualSelection(studentsAsync),

          if (_isGroupAlert
              ? (_selectedUniversity != null && _selectedSpecialization != null)
              : (_selectedStudent != null)) ...[
            SizedBox(height: 24.h),
            _buildSelectionRow(),
            SizedBox(height: 24.h),
            Text(
              'تفاصيل الواجب أو الكويز',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'اكتب هنا تفاصيل المهمة المطلوبة من الطالب...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 32.h),
            SizedBox(
              width: double.infinity,
              height: 55.h,
              child: ElevatedButton(
                onPressed: _isSending ? null : _sendAlert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: _isSending
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'إرسال التنبيه الآن',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoBox(String msg) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_rounded, color: Colors.blue),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.blue.shade900,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertScopeToggle() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          _scopeOption('القسم الأكاديمي', true),
          _scopeOption('طالب محدد', false),
        ],
      ),
    );
  }

  Widget _scopeOption(String label, bool value) {
    final active = _isGroupAlert == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _isGroupAlert = value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? Colors.blue : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupSelection(
    AsyncValue<List<String>> unis,
    AsyncValue<List<String>> specs,
  ) {
    return Column(
      children: [
        _miniDropdown(
          'اختيار الجامعة',
          _selectedUniversity,
          unis.value ?? [],
          (v) => setState(() => _selectedUniversity = v),
        ),
        SizedBox(height: 12.h),
        _miniDropdown(
          'اختيار التخصص',
          _selectedSpecialization,
          specs.value ?? [],
          (v) => setState(() => _selectedSpecialization = v),
        ),
      ],
    );
  }

  Widget _buildIndividualSelection(
    AsyncValue<List<StudentModel>> studentsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'اختر الطالب',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
        ),
        SizedBox(height: 12.h),
        TextField(
          onChanged: (v) => setState(() => _studentQuery = v),
          decoration: InputDecoration(
            hintText: 'ابحث عن اسم الطالب...',
            prefixIcon: const Icon(Icons.person_search_rounded),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 150.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: studentsAsync.when(
            data: (list) => ListView.builder(
              itemCount: list.length,
              itemBuilder: (c, i) => ListTile(
                title: Text(
                  list[i].name,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: _selectedStudent?.id == list[i].id
                        ? FontWeight.w900
                        : null,
                  ),
                ),
                subtitle: Text(
                  '${list[i].university} - ${list[i].specialization}',
                  style: TextStyle(fontSize: 10.sp),
                ),
                trailing: _selectedStudent?.id == list[i].id
                    ? const Icon(Icons.check_circle, color: Colors.blue)
                    : null,
                onTap: () => setState(() => _selectedStudent = list[i]),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ),
      ],
    );
  }

  Widget _miniDropdown(
    String hint,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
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
            ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSelectionRow() {
    return Row(
      children: [
        Expanded(child: _typeBtn(ProblemType.homework, 'واجب منزلي')),
        SizedBox(width: 12.w),
        Expanded(child: _typeBtn(ProblemType.quiz, 'كويز / اختبار')),
      ],
    );
  }

  Widget _typeBtn(ProblemType type, String label) {
    final isSelected = _selectedType == type;
    return InkWell(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade200,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
              fontSize: 11.sp,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendAlert() async {
    if (_isGroupAlert
        ? (_selectedUniversity == null || _selectedSpecialization == null)
        : (_selectedStudent == null))
      return;
    if (_descController.text.trim().isEmpty) {
      AppUtils.showSnackBar(context, 'يرجى كتابة التفاصيل', isError: true);
      return;
    }

    setState(() => _isSending = true);
    try {
      final user = ref.read(authControllerProvider).value;
      final problem = ProblemModel(
        id: const Uuid().v4(),
        studentId: _isGroupAlert ? null : _selectedStudent!.id,
        isGroupAlert: _isGroupAlert,
        reportedBy: user?.id ?? 'system',
        type: _selectedType,
        description: _descController.text.trim(),
        status: ProblemStatus.open,
        priority: ProblemPriority.medium,
        studentUniversity: _isGroupAlert
            ? _selectedUniversity
            : _selectedStudent!.university,
        studentSpecialization: _isGroupAlert
            ? _selectedSpecialization
            : _selectedStudent!.specialization,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(problemRepositoryProvider).reportProblem(problem);

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم إرسال التنبيه بنجاح ✅');
        setState(() {
          _selectedStudent = null;
          _descController.clear();
        });
      }
    } catch (e) {
      AppUtils.showSnackBar(
        context,
        'حدث خطأ أثناء الإرسال: $e',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}
