import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../../providers/feature_providers.dart';
import '../../core/constants/enums.dart';
import '../../models/problem_model.dart';
import '../../models/student_model.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/motivational_utils.dart';
import '../../providers/auth_controller.dart';

class ProblemManagementScreen extends ConsumerStatefulWidget {
  const ProblemManagementScreen({super.key});

  @override
  ConsumerState<ProblemManagementScreen> createState() =>
      _ProblemManagementScreenState();
}

class _ProblemManagementScreenState
    extends ConsumerState<ProblemManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  ProblemStatus? _statusFilter;
  ProblemPriority? _priorityFilter;
  StudentModel? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final problemsAsync = ref.watch(recentProblemsProvider);
    final studentsAsync = ref.watch(studentsListProvider(''));
    final user = ref.watch(authControllerProvider).value;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          'مركز إدارة وحل البلاغات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(160.h),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  children: [
                    studentsAsync.when(
                      data: (students) => Autocomplete<StudentModel>(
                        optionsBuilder: (textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return const Iterable<StudentModel>.empty();
                          }
                          return students.where((student) {
                            return student.name.contains(
                                  textEditingValue.text,
                                ) ||
                                student.phone.contains(textEditingValue.text);
                          });
                        },
                        displayStringForOption: (option) => option.name,
                        onSelected: (selection) {
                          setState(() => _selectedStudent = selection);
                        },
                        fieldViewBuilder:
                            (
                              context,
                              controller,
                              focusNode,
                              onEditingComplete,
                            ) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                onEditingComplete: onEditingComplete,
                                decoration: InputDecoration(
                                  hintText: 'ابحث عن طالب لمراجعة سجله...',
                                  prefixIcon: const Icon(
                                    Icons.person_search,
                                    color: Color(0xFF2563EB),
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 0,
                                    horizontal: 16.w,
                                  ),
                                  suffixIcon:
                                      _selectedStudent != null ||
                                          controller.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: () {
                                            controller.clear();
                                            setState(
                                              () => _selectedStudent = null,
                                            );
                                          },
                                        )
                                      : null,
                                ),
                              );
                            },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              child: SizedBox(
                                width: 300,
                                height: 200,
                                child: ListView.builder(
                                  padding: const EdgeInsets.all(8),
                                  itemCount: options.length,
                                  itemBuilder: (context, index) {
                                    final option = options.elementAt(index);
                                    return ListTile(
                                      title: Text(option.name),
                                      subtitle: Text(option.university),
                                      onTap: () => onSelected(option),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    SizedBox(height: 10.h),
                    TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'البحث في محتوى البلاغات المستلمة...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFFF59E0B),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 0,
                          horizontal: 16.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: const Color(0xFF2563EB),
                unselectedLabelColor: Colors.blueGrey,
                indicatorColor: const Color(0xFF2563EB),
                tabs: const [
                  Tab(text: '🚨 التحضير والغياب'),
                  Tab(text: '📋 المهام'),
                  Tab(text: '⚙️ الدعم والبيانات'),
                  Tab(text: '🌐 كافة البلاغات'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: problemsAsync.when(
        data: (problems) {
          final permissionsAsync = ref.watch(problemPermissionsProvider);

          return permissionsAsync.when(
            data: (permissions) {
              // Role-based filtering
              List<ProblemModel> roleFilteredProblems = problems;

              // Admin sees everything
              if (user.role != UserRole.admin) {
                // Get allowed types for this user's role
                final allowedTypes = permissions[user.role.name] ?? [];

                // If permissions are not configured for this role,
                // we fallback to the old hardcoded logic OR default to empty.
                // To ensure the system works as expected after this update,
                // we should check if the permissions map is empty (brand new system).
                // If map is completely empty, we might want to allow "communication" full access
                // temporarily or default to empty.
                // However, strictly following the "Fix incomplete sections" objective,
                // we should rely on the configuration.

                // EXCEPT: if permissions map is empty, we might want to fallback to legacy?
                // No, let's enforce the system. The admin can set permissions easily.

                roleFilteredProblems = problems.where((p) {
                  return allowedTypes.contains(p.type.name);
                }).toList();
              }

              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MotivationalUtils.getGreeting(user.name),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tips_and_updates_rounded,
                                color: Colors.amber,
                                size: 12.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                MotivationalUtils.getSmartNudge(
                                  openProblems: roleFilteredProblems
                                      .where(
                                        (p) => p.status == ProblemStatus.open,
                                      )
                                      .length,
                                ),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildModernStats(roleFilteredProblems),
                  _buildFilterBar(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildFilteredList(roleFilteredProblems, [
                          ProblemType.attendance,
                          ProblemType.lowAttendance,
                          ProblemType.noAttendanceToday,
                        ]),
                        _buildFilteredList(roleFilteredProblems, [
                          ProblemType.homework,
                          ProblemType.quiz,
                          ProblemType.exam,
                          ProblemType.missingGrade,
                        ]),
                        _buildFilteredList(roleFilteredProblems, [
                          ProblemType.platform,
                          ProblemType.payment,
                          ProblemType.dataCorrection,
                          ProblemType.withdrawnStudent,
                          ProblemType.incorrectCredentials,
                        ]),
                        _buildFilteredList(
                          roleFilteredProblems,
                          ProblemType.values,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFF2563EB)),
            ),
            error: (e, _) =>
                Center(child: Text('Error loading permissions: $e')),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF2563EB)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildModernStats(List<ProblemModel> problems) {
    final openCount = problems
        .where((p) => p.status == ProblemStatus.open)
        .length;
    final inProgress = problems
        .where((p) => p.status == ProblemStatus.inProgress)
        .length;
    final highPriority = problems
        .where((p) => p.priority == ProblemPriority.high)
        .length;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _statItem('بلاغات مفتوحة', '$openCount', Colors.redAccent),
          _statItem('قيد المعالجة', '$inProgress', Colors.orange),
          _statItem('عاجلة جداً', '$highPriority', Colors.deepPurple),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10.sp, color: Colors.blueGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          _dropdownFilter<ProblemStatus>(
            value: _statusFilter,
            items: ProblemStatus.values,
            label: 'الحالة',
            onChanged: (v) => setState(() => _statusFilter = v),
            itemLabel: (s) => s.arabicName,
          ),
          SizedBox(width: 12.w),
          _dropdownFilter<ProblemPriority>(
            value: _priorityFilter,
            items: ProblemPriority.values,
            label: 'الأولوية',
            onChanged: (v) => setState(() => _priorityFilter = v),
            itemLabel: (p) => p.arabicName,
          ),
        ],
      ),
    );
  }

  Widget _dropdownFilter<T>({
    required T? value,
    required List<T> items,
    required String label,
    required Function(T?) onChanged,
    required String Function(T) itemLabel,
  }) {
    return Expanded(
      child: DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 11.sp),
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
        ),
        items: [
          const DropdownMenuItem(value: null, child: Text('الكل')),
          ...items.map(
            (i) => DropdownMenuItem(value: i, child: Text(itemLabel(i))),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildFilteredList(
    List<ProblemModel> problems,
    List<ProblemType> types,
  ) {
    final filtered = problems.where((p) {
      if (!types.contains(p.type)) return false;
      if (_statusFilter != null && p.status != _statusFilter) return false;
      if (_priorityFilter != null && p.priority != _priorityFilter)
        return false;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return p.description.toLowerCase().contains(query);
      }
      if (_selectedStudent != null) {
        if (p.studentId != _selectedStudent!.id) return false;
      }
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_turned_in_outlined,
              size: 64.sp,
              color: Colors.grey.shade300,
            ),
            SizedBox(height: 16.h),
            Text(
              'لا توجد بلاغات في هذا القسم تفي بالمعايير',
              style: TextStyle(color: Colors.blueGrey, fontSize: 13.sp),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(20.w),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _ProblemCard(problem: filtered[index]),
    );
  }
}

class _ProblemCard extends ConsumerStatefulWidget {
  final ProblemModel problem;
  const _ProblemCard({required this.problem});

  @override
  ConsumerState<_ProblemCard> createState() => _ProblemCardState();
}

class _ProblemCardState extends ConsumerState<_ProblemCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final studentAsync = widget.problem.studentId != null
        ? ref.watch(studentByIdProvider(widget.problem.studentId!))
        : const AsyncValue<StudentModel?>.data(null);
    final staffList = ref.watch(staffListProvider).value ?? [];

    final reporter = staffList
        .where((s) => s.id == widget.problem.reportedBy)
        .firstOrNull;
    final assigned = staffList
        .where((s) => s.id == widget.problem.assignedTo)
        .firstOrNull;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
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
        border: Border.all(
          color: widget.problem.priority.color.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDescription(),
                if (widget.problem.attachmentBase64 != null) ...[
                  SizedBox(height: 12.h),
                  _buildAttachmentPreview(widget.problem.attachmentBase64!),
                ],
                SizedBox(height: 12.h),
                studentAsync.when(
                  data: (s) => s == null
                      ? const SizedBox()
                      : Row(
                          children: [
                            Expanded(
                              child: _infoRow(
                                Icons.person_outline,
                                'الطالب: ${s.name} (${s.university})',
                              ),
                            ),
                            _miniComm(
                              Icons.chat_bubble_rounded,
                              Colors.green,
                              () => AppUtils.shareToWhatsApp(
                                phone: s.phone,
                                message:
                                    'مرحباً ${s.name}، بخصوص بلاغك رقم ${widget.problem.id.substring(0, 8)}...',
                              ),
                            ),
                            SizedBox(width: 8.w),
                            _miniComm(
                              Icons.call_rounded,
                              Colors.blue,
                              () => AppUtils.makePhoneCall(s.phone),
                            ),
                          ],
                        ),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
                _infoRow(
                  Icons.history,
                  'أبلغ عنه: ${reporter?.name ?? "النظام"} • ${DateFormat('yyyy/MM/dd HH:mm').format(widget.problem.createdAt)}',
                ),
                if (assigned != null)
                  _infoRow(
                    Icons.assignment_ind_outlined,
                    'مُسند إلى: ${assigned.name}',
                    color: Colors.blue,
                  ),

                if (widget.problem.solution != null) ...[
                  const Divider(),
                  _infoRow(
                    Icons.check_circle_outline,
                    'الحل: ${widget.problem.solution}',
                    color: Colors.green,
                  ),
                  if (widget.problem.solutionBase64 != null)
                    _buildAttachmentPreview(widget.problem.solutionBase64!),
                ],

                if (_isExpanded) ...[const Divider(), _buildActions()],
              ],
            ),
          ),
          _buildExpandToggle(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: widget.problem.priority.color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Row(
        children: [
          _badge(
            widget.problem.priority.arabicName,
            widget.problem.priority.color,
          ),
          SizedBox(width: 8.w),
          _badge(widget.problem.type.arabicName, Colors.blueGrey),
          const Spacer(),
          _statusBadge(widget.problem.status),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.problem.description,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 13.sp,
        color: const Color(0xFF1E293B),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: color ?? Colors.blueGrey),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11.sp,
                color: color ?? Colors.blueGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentPreview(String base64) {
    return InkWell(
      onTap: () => AppUtils.showImageDialog(context, base64),
      child: Stack(
        children: [
          Container(
            height: 120.h,
            width: double.infinity,
            margin: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              image: DecorationImage(
                image: AppUtils.imageProviderFromPath(base64),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            bottom: 16.h,
            left: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.zoom_in_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'تكبير الصورة',
                    style: TextStyle(color: Colors.white, fontSize: 9.sp),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات الحل والمتابعة',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _actionBtn(
                'تم الحل',
                Colors.green,
                Icons.check_circle,
                () => _showUpdateDialog(ProblemStatus.resolved),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _actionBtn(
                'قيد العمل',
                Colors.orange,
                Icons.pending_actions,
                () => _showUpdateDialog(ProblemStatus.inProgress),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: _actionBtn(
                'رفض',
                Colors.red,
                Icons.cancel,
                () => _showUpdateDialog(ProblemStatus.rejected),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _actionBtn(
                'إسناد',
                Colors.blue,
                Icons.person_add_alt_1,
                () => _showAssignmentSheet(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionBtn(
    String label,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16.sp),
      label: Text(
        label,
        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  void _showUpdateDialog(ProblemStatus status) {
    final commentController = TextEditingController();
    String? base64Image;

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Text(
            status == ProblemStatus.resolved
                ? 'توثيق حل المشكلة'
                : 'تحديث الحالة',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'اكتب الرد أو الإجراء المتخذ...',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                if (base64Image != null)
                  Container(
                    height: 100.h,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      image: DecorationImage(
                        image: AppUtils.imageProviderFromPath(base64Image!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 50,
                    );
                    if (image != null) {
                      final base64 = await AppUtils.fileToBase64(
                        File(image.path),
                      );
                      setDialogState(() => base64Image = base64);
                    }
                  },
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('إرفاق صورة إثبات (اختياري)'),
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
                if (commentController.text.trim().isEmpty) {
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
                      widget.problem.id,
                      status,
                      solution: commentController.text.trim(),
                      solutionBase64: base64Image,
                    );
                if (c.mounted) {
                  Navigator.pop(c);
                  AppUtils.showSnackBar(context, 'تم التحديث بنجاح');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: status.color),
              child: const Text('تأكيد وحفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAssignmentSheet() {
    final staffListAsync = ref.watch(staffListProvider);
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إسناد المشكلة لموظف معين',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: staffListAsync.when(
                data: (staff) => ListView.builder(
                  itemCount: staff.length,
                  itemBuilder: (c, i) => ListTile(
                    leading: CircleAvatar(child: Text(staff[i].name[0])),
                    title: Text(staff[i].name),
                    subtitle: Text(staff[i].role.name),
                    onTap: () async {
                      await ref
                          .read(problemRepositoryProvider)
                          .assignProblem(widget.problem.id, staff[i].id);
                      if (context.mounted) {
                        Navigator.pop(context);
                        AppUtils.showSnackBar(
                          context,
                          'تم الإسناد لـ ${staff[i].name}',
                        );
                      }
                    },
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('خطأ في تحميل الموظفين'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandToggle() {
    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        height: 35.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
        ),
        child: Icon(
          _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _statusBadge(ProblemStatus s) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: s.color,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        s.arabicName,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _miniComm(IconData i, Color c, VoidCallback onTap) {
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
