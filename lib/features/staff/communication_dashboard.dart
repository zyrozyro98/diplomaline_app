import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/app_utils.dart';
import '../../models/student_model.dart';

import '../chat/staff_chat_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import 'widgets/staff_attendance_widget.dart';
import '../../models/attendance_model.dart';
import '../../models/problem_model.dart';
import '../../models/notification_model.dart';
import '../../models/task_model.dart';
import '../tasks/problem_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';

class CommunicationDashboard extends ConsumerStatefulWidget {
  const CommunicationDashboard({super.key});

  @override
  ConsumerState<CommunicationDashboard> createState() =>
      _CommunicationDashboardState();
}

class _CommunicationDashboardState extends ConsumerState<CommunicationDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _gallerySearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _gallerySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).value;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(context, user, innerBoxIsScrolled),
                SliverToBoxAdapter(child: const StaffAttendanceWidget()),
                SliverToBoxAdapter(child: _buildOperationStats(ref)),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    PreferredSize(
                      preferredSize: Size.fromHeight(48.h),
                      child: Container(
                        color: const Color(0xFFF8FAFC),
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: const Color(0xFF2563EB),
                          unselectedLabelColor: const Color(0xFF64748B),
                          indicatorColor: const Color(0xFF2563EB),
                          indicatorWeight: 3,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.sp,
                          ),
                          tabs: const [
                            Tab(text: 'دليل الطلاب'),
                            Tab(text: 'معرض الحضور'),
                            Tab(text: 'إثباتات الحلول'),
                            Tab(text: 'بلاغات صادرة'),
                            Tab(text: 'بلاغات واردة'),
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
                _StudentsTab(
                  searchQuery: _searchQuery,
                  onSearch: (v) => setState(() => _searchQuery = v),
                ),
                _AttendanceGalleryTab(
                  searchQuery: _searchQuery,
                  onSearch: (v) => setState(() => _searchQuery = v),
                ),
                const _SolutionGalleryTab(),
                const _OutgoingReportsTab(),
                const _IncomingReportsTab(),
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
              colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'مركز دبلومالاين للاتصال • Communications',
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'مرحباً، ${user?.name.split(' ')[0] ?? "المتخصص"} 💬',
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
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildOperationStats(WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);
    return problems.maybeWhen(
      data: (list) {
        final pending = list
            .where((p) => p.status == ProblemStatus.open)
            .length;
        return Padding(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
          child: Row(
            children: [
              Expanded(
                child: _statCard(
                  'بلاغات عالقة',
                  '$pending',
                  Colors.orange,
                  Icons.warning_amber_rounded,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _statCard(
                  'طلاب تم التواصل',
                  '24',
                  Colors.green,
                  Icons.check_circle_rounded,
                ),
              ),
            ],
          ),
        );
      },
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

class _StudentsTab extends ConsumerWidget {
  final String searchQuery;
  final ValueChanged<String> onSearch;
  const _StudentsTab({required this.searchQuery, required this.onSearch});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(studentsListProvider(searchQuery));
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(24.w),
          child: TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'البحث عن طالب...',
              prefixIcon: const Icon(Icons.search, color: Colors.blue),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: students.when(
            data: (list) => ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              itemCount: list.length,
              itemBuilder: (c, i) => _StudentCommTile(student: list[i]),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
        ),
      ],
    );
  }
}

class _StudentCommTile extends StatelessWidget {
  final StudentModel student;
  const _StudentCommTile({required this.student});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showStudentInfo(context),
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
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
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24.r,
                  backgroundColor: Colors.blue.shade50,
                  child: Text(
                    student.name[0],
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w900,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15.sp,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.account_balance_rounded,
                            size: 12.sp,
                            color: Colors.grey,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${student.university} • ${student.specialization}',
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
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: student.status == StudentStatus.active
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    student.status == StudentStatus.active ? 'نشط' : 'منسحب',
                    style: TextStyle(
                      color: student.status == StudentStatus.active
                          ? Colors.green
                          : Colors.orange,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            const Divider(height: 1),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _commAction(
                  Icons.notifications_active_outlined,
                  'تنبيه',
                  Colors.orange,
                  () => showDialog(
                    context: context,
                    builder: (c) => _SendAlertDialog(student: student),
                  ),
                ),
                _commAction(
                  Icons.chat_bubble_outline_rounded,
                  'واتساب',
                  Colors.green,
                  () => AppUtils.shareToWhatsApp(
                    phone: student.phone,
                    message: 'مرحباً ${student.name}',
                  ),
                ),
                _commAction(
                  Icons.call_outlined,
                  'اتصال',
                  Colors.blue,
                  () => AppUtils.makePhoneCall(student.phone),
                ),
                _commAction(
                  Icons.sms_outlined,
                  'رسالة',
                  Colors.indigo,
                  () => AppUtils.sendSMS(
                    phone: student.phone,
                    message: 'مرحباً ${student.name}',
                  ),
                ),
                _commAction(
                  Icons.report_problem_outlined,
                  'بلاغ',
                  Colors.redAccent,
                  () => showDialog(
                    context: context,
                    builder: (c) => ProblemDialog(
                      studentId: student.id,
                      initialType: ProblemType.attendance,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStudentInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Row(
          children: [
            const Icon(Icons.person_pin_rounded, color: Colors.blue),
            SizedBox(width: 8.w),
            const Text('بيانات الطالب'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoItem('الاسم:', student.name, Icons.person),
            _infoItem('رقم الهاتف:', student.phone, Icons.phone),
            _infoItem('الجامعة:', student.university, Icons.school),
            _infoItem('التخصص:', student.specialization, Icons.book),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: Colors.blueGrey),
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
                  value,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _commAction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.sp,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceGalleryTab extends ConsumerStatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearch;
  const _AttendanceGalleryTab({
    required this.searchQuery,
    required this.onSearch,
  });

  @override
  ConsumerState<_AttendanceGalleryTab> createState() =>
      _AttendanceGalleryTabState();
}

class _AttendanceGalleryTabState extends ConsumerState<_AttendanceGalleryTab> {
  String? _selectedUniversity;
  String? _selectedSpecialization;
  String? _selectedBatch;
  String _sortBy = 'newest'; // newest, oldest

  @override
  Widget build(BuildContext context) {
    final attendance = ref.watch(dailyAttendanceProvider(AppUtils.saudiNow));
    final students = ref.watch(studentsListProvider('')).value ?? [];
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);
    final batchesAsync = ref.watch(batchesProvider);

    return attendance.when(
      data: (list) {
        // Filter by student name, university, and specialization
        final filtered = list.where((a) {
          final s = students
              .where((student) => student.id == a.studentId)
              .firstOrNull;
          if (s == null) return false;

          // Search Query (Now matches Specialization too)
          if (widget.searchQuery.isNotEmpty) {
            final q = widget.searchQuery.toLowerCase();
            final match =
                s.name.toLowerCase().contains(q) ||
                s.university.toLowerCase().contains(q) ||
                s.specialization.toLowerCase().contains(q);
            if (!match) return false;
          }

          // University Filter
          if (_selectedUniversity != null &&
              s.university != _selectedUniversity) {
            return false;
          }

          // Specialization Filter
          if (_selectedSpecialization != null &&
              s.specialization != _selectedSpecialization) {
            return false;
          }

          // Batch Filter
          if (_selectedBatch != null && s.batch != _selectedBatch) {
            return false;
          }

          return true;
        }).toList();

        // SORTING
        if (_sortBy == 'newest') {
          filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        } else {
          filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        }

        return Column(
          children: [
            _buildSearchBarWithFilters(
              universitiesAsync,
              specializationsAsync,
              batchesAsync,
            ),
            if (filtered.isEmpty)
              Expanded(
                child: _buildEmptyState(
                  'لا يوجد نتائج تطابق بحثك',
                  Icons.search_off_rounded,
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 0.7, // Slightly adjusted for better fit
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (c, i) =>
                      _AttendanceEvidenceCard(attendance: filtered[i]),
                ),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSearchBarWithFilters(
    AsyncValue<List<String>> universitiesAsync,
    AsyncValue<List<String>> specializationsAsync,
    AsyncValue<List<String>> batchesAsync,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
      child: Column(
        children: [
          TextField(
            onChanged: widget.onSearch,
            decoration: InputDecoration(
              hintText: 'بحث باسم الطالب أو الجامعة...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF2563EB),
              ),
              filled: true,
              fillColor: Colors.white,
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
              SizedBox(width: 8.w),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.sort_rounded,
                    color: Color(0xFF2563EB),
                  ),
                  onSelected: (v) => setState(() => _sortBy = v),
                  itemBuilder: (c) => [
                    const PopupMenuItem(value: 'newest', child: Text('الأحدث')),
                    const PopupMenuItem(value: 'oldest', child: Text('الأقدم')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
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
        border: Border.all(color: Colors.grey.shade100),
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

  Widget _buildEmptyState(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64.sp, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            msg,
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}

class _AttendanceEvidenceCard extends ConsumerWidget {
  final AttendanceModel attendance;
  const _AttendanceEvidenceCard({required this.attendance});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(studentByIdProvider(attendance.studentId));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                  child: attendance.imageUrl != null
                      ? AppUtils.imageFromProvider(
                          attendance.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                      : Container(
                          color: Colors.grey.shade100,
                          width: double.infinity,
                          child: const Icon(Icons.image_not_supported_outlined),
                        ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: _statusChip(attendance),
                ),
                if (attendance.isCommunicated)
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                studentAsync.maybeWhen(
                  data: (s) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s?.name ?? 'طالب غير معروف',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11.sp,
                        ),
                      ),
                      Text(
                        '${s?.university ?? '...'} • ${s?.specialization ?? '...'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  orElse: () => const SizedBox(height: 30),
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _galAction(
                      Icons.download_rounded,
                      const Color(0xFF3B82F6),
                      () {
                        if (attendance.imageUrl != null) {
                          AppUtils.saveToGallery(context, attendance.imageUrl!);
                        }
                      },
                      label: 'حفظ',
                    ),
                    _galAction(
                      Icons.chat_bubble_outline_rounded,
                      const Color(0xFF22C55E),
                      () async {
                        final s = studentAsync.value;
                        if (s != null && attendance.imageUrl != null) {
                          await ref
                              .read(attendanceRepositoryProvider)
                              .markAsCommunicated(attendance.id);
                          AppUtils.shareToWhatsApp(
                            phone: s.phone,
                            message:
                                'مرحباً ${s.name} 👋\nمرفق لكم إثبات التحضير الخاص بك لليوم. نتمنى لك التوفيق ✨',
                          );
                        }
                      },
                      label: 'إرسال',
                    ),
                    _galAction(
                      Icons.remove_red_eye_outlined,
                      const Color(0xFF6366F1),
                      () {
                        ref
                            .read(attendanceRepositoryProvider)
                            .markAsViewed(attendance.id);
                        AppUtils.showImageDialog(
                          context,
                          attendance.imageUrl ?? '',
                        );
                      },
                      label: 'عرض',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(AttendanceModel a) {
    bool done = a.isCommunicated;
    bool seen = a.isViewed;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: (done ? Colors.green : (seen ? Colors.orange : Colors.grey))
            .withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        done ? 'تم الإرسال' : (seen ? 'تمت المعاينة' : 'بانتظار المعالجة'),
        style: TextStyle(
          color: Colors.white,
          fontSize: 8.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _galAction(
    IconData i,
    Color c,
    VoidCallback onTap, {
    required String label,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            Icon(i, color: c, size: 16.sp),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: c,
                fontSize: 8.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutgoingReportsTab extends ConsumerWidget {
  const _OutgoingReportsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);
    final user = ref.watch(authControllerProvider).value;

    return problems.when(
      data: (list) {
        final filtered = list.where((p) => p.reportedBy == user?.id).toList();
        if (filtered.isEmpty) {
          return const Center(child: Text('لم تقم بإرسال أي بلاغات حالياً'));
        }
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: filtered.length,
          itemBuilder: (c, i) => _ReportFollowUpCard(problem: filtered[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }
}

class _IncomingReportsTab extends ConsumerWidget {
  const _IncomingReportsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problems = ref.watch(recentProblemsProvider);
    final user = ref.watch(authControllerProvider).value;

    return problems.when(
      data: (list) {
        final filtered = list
            .where((p) {
              // Incoming: assigned to them OR specific types for communication follow-up
              if (p.reportedBy == user?.id) return false;
              if (p.assignedTo == user?.id) return true;

              return p.type == ProblemType.attendance ||
                  p.type == ProblemType.lowAttendance ||
                  p.type == ProblemType.noAttendanceToday ||
                  p.type == ProblemType.homework ||
                  p.type == ProblemType.quiz ||
                  p.type == ProblemType.exam ||
                  p.type == ProblemType.missingGrade ||
                  p.type == ProblemType.payment ||
                  p.type == ProblemType.platform ||
                  p.type == ProblemType.incorrectCredentials;
            })
            .where(
              (p) =>
                  p.status != ProblemStatus.resolved &&
                  p.status != ProblemStatus.closed,
            )
            .toList();

        if (filtered.isEmpty) {
          return const Center(child: Text('لا توجد بلاغات واردة للمراجعة'));
        }

        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: filtered.length,
          itemBuilder: (c, i) => _ReportFollowUpCard(problem: filtered[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }
}

class _ReportFollowUpCard extends ConsumerWidget {
  final ProblemModel problem;
  const _ReportFollowUpCard({required this.problem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final studentAsync = ref.watch(
      studentByIdProvider(problem.studentId ?? ''),
    );

    final isOutgoing = user?.id == problem.reportedBy;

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
        border: Border.all(
          color: _getPriorityColor(problem.priority).withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getPriorityColor(
                    problem.priority,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  problem.type.arabicName,
                  style: TextStyle(
                    color: _getPriorityColor(problem.priority),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'منذ ${AppUtils.formatRelativeTime(problem.createdAt)}',
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (problem.isGroupAlert) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (c) => _GroupAlertStudentsDialog(problem: problem),
                ),
                icon: const Icon(Icons.people_alt_rounded),
                label: const Text('عرض قائمة الطلاب (بلاغ جماعي)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
          ] else
            studentAsync.when(
              data: (student) => student != null
                  ? Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 14,
                            color: Colors.blue,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            student.name,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            student.university,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
          Text(
            problem.description,
            style: TextStyle(
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
              height: 1.5,
            ),
          ),
          SizedBox(height: 16.h),
          if (!problem.isGroupAlert)
            studentAsync.maybeWhen(
              data: (student) => student != null
                  ? Column(
                      children: [
                        Row(
                          children: [
                            _commIconButton(
                              Icons.chat_bubble_rounded,
                              'واتساب',
                              Colors.green,
                              () => AppUtils.shareToWhatsApp(
                                phone: student.phone,
                                message:
                                    'مرحباً ${student.name}، بخصوص البلاغ: ${problem.type.arabicName}',
                              ),
                            ),
                            SizedBox(width: 8.w),
                            _commIconButton(
                              Icons.sms_rounded,
                              'SMS',
                              Colors.indigo,
                              () => AppUtils.sendSMS(
                                phone: student.phone,
                                message:
                                    'مرحباً ${student.name}، بخصوص البلاغ: ${problem.type.arabicName}',
                              ),
                            ),
                            SizedBox(width: 8.w),
                            _commIconButton(
                              Icons.call_rounded,
                              'اتصال',
                              Colors.blue,
                              () => AppUtils.makePhoneCall(student.phone),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        if (isOutgoing)
                          _buildOutgoingActions(context)
                        else
                          _buildIncomingActions(context, ref),
                      ],
                    )
                  : const SizedBox(),
              orElse: () => isOutgoing
                  ? _buildOutgoingActions(context)
                  : _buildIncomingActions(context, ref),
            )
          else ...[
            if (isOutgoing)
              _buildOutgoingActions(context)
            else
              _buildIncomingActions(context, ref),
          ],
        ],
      ),
    );
  }

  Widget _buildOutgoingActions(BuildContext context) {
    bool hasReply =
        (problem.solution != null && problem.solution!.isNotEmpty) ||
        problem.solutionBase64 != null;

    if (!hasReply) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        child: Center(
          child: Text(
            'في انتظار المعالجة...',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => showDialog(
          context: context,
          builder: (c) => _ViewReplyDialog(problem: problem),
        ),
        icon: const Icon(Icons.visibility_rounded, size: 18),
        label: const Text('معاينة الرد / الحل'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }

  Widget _buildIncomingActions(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showReplyDialog(context, ref),
            icon: const Icon(Icons.reply_rounded, size: 18),
            label: const Text('الرد على البلاغ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showCloseDialog(context, ref),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: const Text('إغلاق البلاغ'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.green,
              side: const BorderSide(color: Colors.green),
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _commIconButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color.withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 18.sp),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReplyDialog(BuildContext context, WidgetRef ref) {
    final noteController = TextEditingController();
    String? base64Image;

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Row(
            children: [
              const Icon(Icons.reply_rounded, color: Color(0xFF2563EB)),
              SizedBox(width: 8.w),
              const Text('إرسال رد على البلاغ'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: noteController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'اكتب تفاصيل الرد هنا...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: 16.h),
                if (base64Image != null)
                  Stack(
                    children: [
                      Container(
                        height: 150.h,
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: 12.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          image: DecorationImage(
                            image: AppUtils.imageProviderFromPath(base64Image!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () =>
                              setDialogState(() => base64Image = null),
                        ),
                      ),
                    ],
                  ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 60,
                    );
                    if (image != null) {
                      final base64 = await AppUtils.fileToBase64(
                        File(image.path),
                      );
                      setDialogState(() => base64Image = base64);
                    }
                  },
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('إرفاق صورة (إثبات التواصل)'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 45.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (noteController.text.trim().isEmpty) {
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
                      solution: noteController.text,
                      solutionBase64: base64Image,
                    );
                if (c.mounted) {
                  Navigator.pop(c);
                  AppUtils.showSnackBar(context, 'تم إرسال الرد بنجاح');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text('إرسال الرد'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCloseDialog(BuildContext context, WidgetRef ref) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const Text('تأكيد إغلاق البلاغ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('هل أنت متأكد من معالجة وإغلاق هذا البلاغ نهائياً؟'),
            SizedBox(height: 16.h),
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                labelText: 'ملاحظة نهائية (اختياري)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(problemRepositoryProvider)
                  .updateProblemStatus(
                    problem.id,
                    ProblemStatus.resolved,
                    solution: noteController.text.isNotEmpty
                        ? noteController.text
                        : 'تم التواصل والإغلاق بواسطة موظف التواصل',
                  );
              if (c.mounted) {
                Navigator.pop(c);
                AppUtils.showSnackBar(context, 'تم إغلاق البلاغ بنجاح');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('تأكيد الإغلاق'),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(ProblemPriority p) {
    switch (p) {
      case ProblemPriority.high:
        return Colors.red;
      case ProblemPriority.medium:
        return Colors.orange;
      case ProblemPriority.low:
        return Colors.blue;
    }
  }
}

class _ViewReplyDialog extends StatelessWidget {
  final ProblemModel problem;
  const _ViewReplyDialog({required this.problem});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      title: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.green),
          SizedBox(width: 8.w),
          const Text('تفاصيل الرد / الحل'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (problem.solution != null) ...[
              Text(
                'الرد:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                problem.solution!,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16.h),
            ],
            if (problem.solutionBase64 != null) ...[
              Text(
                'المرفقات:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppUtils.imageFromProvider(
                  problem.solutionBase64!,
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => AppUtils.shareFile(
                        context,
                        problem.solutionBase64!,
                        filename: 'solution_image.jpg',
                      ),
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('مشاركة واتساب'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => AppUtils.saveToGallery(
                        context,
                        problem.solutionBase64!,
                      ),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('حفظ بالمعرض'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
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
}

class _SolutionGalleryTab extends ConsumerStatefulWidget {
  const _SolutionGalleryTab();
  @override
  ConsumerState<_SolutionGalleryTab> createState() =>
      _SolutionGalleryTabState();
}

class _SolutionGalleryTabState extends ConsumerState<_SolutionGalleryTab> {
  String _query = '';
  String? _selectedUni;
  String? _selectedSpec;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return Column(
      children: [
        _buildFilters(universitiesAsync, specializationsAsync),
        Expanded(
          child: tasksAsync.when(
            data: (list) {
              final solved = list.where((t) {
                final isDone =
                    t.status == TaskStatus.completed &&
                    t.solutionFiles.isNotEmpty;
                final matchesSearch =
                    t.studentName.contains(_query) || t.title.contains(_query);
                final matchesUni =
                    _selectedUni == null || t.studentUniversity == _selectedUni;
                final matchesSpec =
                    _selectedSpec == null ||
                    t.studentSpecialization == _selectedSpec;
                return isDone && matchesSearch && matchesUni && matchesSpec;
              }).toList();

              if (solved.isEmpty)
                return const Center(
                  child: Text('لا توجد حلول موثقة حالياً للمشاركة'),
                );

              return GridView.builder(
                padding: EdgeInsets.all(24.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.w,
                  mainAxisSpacing: 16.h,
                  childAspectRatio: 0.65,
                ),
                itemCount: solved.length,
                itemBuilder: (c, i) => _SolutionProofCard(task: solved[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(
    AsyncValue<List<String>> unis,
    AsyncValue<List<String>> specs,
  ) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'البحث باسم الطالب أو المهمة...',
              prefixIcon: const Icon(Icons.search_rounded),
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
                child: unis.maybeWhen(
                  data: (l) => _dropdown(
                    'الجامعة',
                    _selectedUni,
                    l,
                    (v) => setState(() => _selectedUni = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: specs.maybeWhen(
                  data: (l) => _dropdown(
                    'التخصص',
                    _selectedSpec,
                    l,
                    (v) => setState(() => _selectedSpec = v),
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

  Widget _dropdown(
    String hint,
    String? val,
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
          value: val,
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

class _SolutionProofCard extends ConsumerStatefulWidget {
  final TaskModel task;
  const _SolutionProofCard({required this.task});
  @override
  ConsumerState<_SolutionProofCard> createState() => _SolutionProofCardState();
}

class _SolutionProofCardState extends ConsumerState<_SolutionProofCard> {
  bool _isCommunicated = false;

  @override
  Widget build(BuildContext context) {
    final studentAsync = ref.watch(studentByIdProvider(widget.task.studentId));
    final proofImage = widget.task.solutionFiles.first;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                  child: AppUtils.imageFromProvider(
                    proofImage,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                if (_isCommunicated)
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.task.studentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11.sp,
                  ),
                ),
                Text(
                  widget.task.title,
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _proofAction(
                      Icons.download_rounded,
                      const Color(0xFF3B82F6),
                      () {
                        AppUtils.saveToGallery(context, proofImage);
                        setState(() => _isCommunicated = true);
                      },
                      label: 'حفظ',
                    ),
                    _proofAction(
                      Icons.chat_bubble_outline_rounded,
                      const Color(0xFF22C55E),
                      () {
                        final s = studentAsync.value;
                        if (s != null) {
                          AppUtils.shareToWhatsApp(
                            phone: s.phone,
                            message:
                                'مرحباً ${s.name} 👋\nتم الانتهاء من حل: ${widget.task.title}\nمرفق لكم إثبات الحل ✨',
                          );
                          setState(() => _isCommunicated = true);
                        } else {
                          AppUtils.shareFile(
                            context,
                            proofImage,
                            filename: 'solution_${widget.task.id}.jpg',
                          );
                          setState(() => _isCommunicated = true);
                        }
                      },
                      label: 'إرسال',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _proofAction(
    IconData i,
    Color c,
    VoidCallback onTap, {
    required String label,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            Icon(i, color: c, size: 16.sp),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: c,
                fontSize: 8.sp,
                fontWeight: FontWeight.bold,
              ),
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

class _SendAlertDialog extends ConsumerStatefulWidget {
  final StudentModel student;
  const _SendAlertDialog({required this.student});

  @override
  ConsumerState<_SendAlertDialog> createState() => _SendAlertDialogState();
}

class _SendAlertDialogState extends ConsumerState<_SendAlertDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  NotificationType _selectedType = NotificationType.system;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      title: Row(
        children: [
          const Icon(Icons.notifications_active_rounded, color: Colors.orange),
          SizedBox(width: 8.w),
          const Text('إرسال تنبيه للطالب'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سيصل هذا التنبيه للطالب: ${widget.student.name}',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'عنوان التنبيه',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: 'نص الرسالة',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              maxLines: 3,
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<NotificationType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'نوع التنبيه',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: NotificationType.system,
                  child: Text('عام / نظام'),
                ),
                DropdownMenuItem(
                  value: NotificationType.payment,
                  child: Text('مالي'),
                ),
                DropdownMenuItem(
                  value: NotificationType.attendance,
                  child: Text('حضور'),
                ),
                DropdownMenuItem(
                  value: NotificationType.task,
                  child: Text('واجب/اختبار'),
                ),
              ],
              onChanged: (v) => setState(() => _selectedType = v!),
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
          onPressed: _isLoading ? null : _sendAlert,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text('إرسال'),
        ),
      ],
    );
  }

  Future<void> _sendAlert() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
      AppUtils.showSnackBar(context, 'يرجى تعبئة جميع الحقول', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();

      final notif = NotificationModel(
        id: '${widget.student.id}_${now.millisecondsSinceEpoch}',
        userId: widget.student.id,
        title: _titleController.text,
        body: _bodyController.text,
        type: _selectedType,
        read: false,
        createdAt: now,
        data: {'senderId': ref.read(authControllerProvider).value?.id},
      );

      await ref.read(notificationRepositoryProvider).sendNotification(notif);

      if (mounted) {
        Navigator.pop(context);
        AppUtils.showSnackBar(context, 'تم إرسال التنبيه بنجاح');
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'فشل الإرسال: $e', isError: true);
        setState(() => _isLoading = false);
      }
    }
  }
}

class _GroupAlertStudentsDialog extends ConsumerWidget {
  final ProblemModel problem;
  const _GroupAlertStudentsDialog({required this.problem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsIdsAsync = ref.watch(
      FutureProvider(
        (ref) => ref.read(problemRepositoryProvider).getReportData(problem.id),
      ),
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      title: Row(
        children: [
          const Icon(Icons.people_alt_rounded, color: Colors.orange),
          SizedBox(width: 8.w),
          const Expanded(child: Text('قائمة الطلاب في البلاغ')),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: studentsIdsAsync.when(
          data: (ids) {
            if (ids.isEmpty) {
              return const Center(
                child: Text('لا توجد بيانات طلاب لهذا البلاغ'),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              itemCount: ids.length,
              itemBuilder: (c, i) {
                final stAsync = ref.watch(studentByIdProvider(ids[i]));
                return stAsync.when(
                  data: (st) => st == null
                      ? const SizedBox()
                      : Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue.shade50,
                                child: Text(
                                  st.name[0],
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      st.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                    Text(
                                      '${st.university} • ${st.specialization}',
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _miniAction(
                                Icons.chat_bubble_rounded,
                                Colors.green,
                                () {
                                  AppUtils.shareToWhatsApp(
                                    phone: st.phone,
                                    message:
                                        'مرحباً ${st.name}، بخصوص مستحقات شهر...',
                                  );
                                },
                              ),
                              SizedBox(width: 8.w),
                              _miniAction(Icons.call, Colors.blue, () {
                                AppUtils.makePhoneCall(st.phone);
                              }),
                            ],
                          ),
                        ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('خطأ في تحميل بيانات الطالب'),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
        ),
      ),
    );
  }

  Widget _miniAction(IconData i, Color c, VoidCallback onTap) {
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
}
