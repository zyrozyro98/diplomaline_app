import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/app_utils.dart';
import '../../core/constants/enums.dart';
import '../../models/student_model.dart';
import '../../providers/feature_providers.dart';
import '../tasks/problem_dialog.dart';

class DataVerificationScreen extends ConsumerStatefulWidget {
  const DataVerificationScreen({super.key});

  @override
  ConsumerState<DataVerificationScreen> createState() =>
      _DataVerificationScreenState();
}

class _DataVerificationScreenState
    extends ConsumerState<DataVerificationScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  StudentModel? _selectedStudent;
  String? _selectedUniversity;
  String? _selectedSpecialization;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchPlatform() async {
    if (_selectedStudent == null) return;

    var url = await ref
        .read(settingsRepositoryProvider)
        .getUniversityUrl(_selectedStudent!.university);

    if (url != null && url.isNotEmpty) {
      url = url.trim();
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      final uri = Uri.parse(url);
      try {
        // Copy credentials before launching for convenience
        Clipboard.setData(
          ClipboardData(text: _selectedStudent!.platformUsername),
        );
        AppUtils.showSnackBar(context, 'تم نسخ اسم المستخدم وفتح المنصة...');

        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          if (mounted) {
            AppUtils.showSnackBar(
              context,
              'تعذر فتح الرابط: $url',
              isError: true,
            );
          }
        }
      } catch (e) {
        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'حدث خطأ أثناء فتح الرابط: $e',
            isError: true,
          );
        }
      }
    } else {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'لم يتم العثور على رابط منصة لجامعة ${_selectedStudent!.university}',
          isError: true,
        );
      }
    }
  }

  void _copyCredentials() {
    if (_selectedStudent == null) return;
    final creds =
        "المستخدم: ${_selectedStudent!.platformUsername}\nالكلمة: ${_selectedStudent!.platformPassword}";
    Clipboard.setData(ClipboardData(text: creds));
    AppUtils.showSnackBar(context, 'تم نسخ جميع بيانات الدخول');
  }

  @override
  Widget build(BuildContext context) {
    // If we have a query, fetch students. If query is empty, maybe don't fetch or fetch all (let's fetch if length > 1 for optimization)
    final studentsAsync = ref.watch(studentsListProvider(_searchQuery));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('التحقق من البيانات'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) {
                      setState(() {
                        _searchQuery = v;
                        _selectedStudent = null;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'ابحث عن طالب (الاسم، الرقم، الهاتف)...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedStudent = null;
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                _buildFilters(ref),
                if (_selectedStudent != null) ...[
                  SizedBox(height: 20.h),
                  _buildSelectedStudentCard(),
                ],
              ],
            ),
          ),
          if (_selectedStudent == null)
            Expanded(
              child: studentsAsync.when(
                data: (students) {
                  // Manual filtering based on university and specialization
                  final filtered = students.where((s) {
                    if (_selectedUniversity != null &&
                        s.university != _selectedUniversity)
                      return false;
                    if (_selectedSpecialization != null &&
                        s.specialization != _selectedSpecialization)
                      return false;
                    return true;
                  }).toList();

                  if (filtered.isEmpty) return _buildNoResults();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 8.h),
                        child: Text(
                          'قائمة الطلاب (${filtered.length})',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 8.h,
                          ),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) =>
                              _buildStudentListItem(filtered[index]),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('خطأ: $e')),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStudentListItem(StudentModel student) {
    return InkWell(
      onTap: () => setState(() => _selectedStudent = student),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFEEF2FF),
              child: Text(
                student.name[0],
                style: const TextStyle(
                  color: Color(0xFF6366F1),
                  fontWeight: FontWeight.bold,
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
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                  Text(
                    '${student.university} - ${student.specialization}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16.sp,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedStudentCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Center(
                  child: Text(
                    _selectedStudent!.name[0],
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedStudent!.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      _selectedStudent!.id.substring(0, 8).toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.blueGrey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _copyBadge(),
            ],
          ),
          SizedBox(height: 20.h),
          const Divider(),
          SizedBox(height: 16.h),
          _verificationRow(
            Icons.school_rounded,
            'الجامعة',
            _selectedStudent!.university,
          ),
          _verificationRow(
            Icons.alternate_email_rounded,
            'اسم المستخدم',
            _selectedStudent!.platformUsername,
            isCode: true,
            onCopy: () {
              Clipboard.setData(
                ClipboardData(text: _selectedStudent!.platformUsername),
              );
              AppUtils.showSnackBar(context, 'تم نسخ اسم المستخدم');
            },
          ),
          _verificationRow(
            Icons.lock_person_rounded,
            'كلمة المرور',
            _selectedStudent!.platformPassword,
            isCode: true,
            isPassword: true,
            onCopy: () {
              Clipboard.setData(
                ClipboardData(text: _selectedStudent!.platformPassword),
              );
              AppUtils.showSnackBar(context, 'تم نسخ كلمة المرور');
            },
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              Expanded(
                child: _actionButton(
                  'دخول للمنصة',
                  Icons.open_in_browser_rounded,
                  const Color(0xFF6366F1),
                  _launchPlatform,
                  isPrimary: true,
                ),
              ),
              SizedBox(width: 12.w),
              Container(
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: IconButton(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (c) => ProblemDialog(
                      studentId: _selectedStudent!.id,
                      initialType: ProblemType.incorrectCredentials,
                    ),
                  ),
                  icon: const Icon(
                    Icons.report_gmailerrorred_rounded,
                    color: Colors.orange,
                  ),
                  tooltip: 'إبلاغ عن خطأ',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'عند الضغط على "دخول للمنصة" سيتم نسخ اسم المستخدم تلقائياً',
            style: TextStyle(
              fontSize: 9.sp,
              color: Colors.blueGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verificationRow(
    IconData icon,
    String label,
    String val, {
    bool isCode = false,
    bool isPassword = false,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 16.sp, color: const Color(0xFF6366F1)),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10.sp, color: Colors.blueGrey),
                ),
                Text(
                  val.isEmpty ? 'غير متوفر' : val,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: isCode ? 'monospace' : null,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null && val.isNotEmpty)
            IconButton(
              onPressed: onCopy,
              icon: Icon(Icons.copy_rounded, size: 18.sp, color: Colors.indigo),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Widget _copyBadge() {
    return InkWell(
      onTap: _copyCredentials,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Icon(Icons.copy_all_rounded, size: 14.sp, color: Colors.green),
            SizedBox(width: 4.w),
            Text(
              'نسخ الكل',
              style: TextStyle(
                fontSize: 9.sp,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Text(
        'لم يتم العثور على نتائج',
        style: TextStyle(color: Colors.blueGrey, fontSize: 13.sp),
      ),
    );
  }

  Widget _actionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? color : Colors.white,
        foregroundColor: isPrimary ? Colors.white : color,
        elevation: isPrimary ? 4 : 0,
        side: isPrimary ? null : BorderSide(color: color.withOpacity(0.2)),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20.sp),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(WidgetRef ref) {
    final universities = ref.watch(universitiesProvider).value ?? [];
    final specializations = ref.watch(specializationsProvider).value ?? [];

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedUniversity,
                hint: Text('الجامعة', style: TextStyle(fontSize: 11.sp)),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: null, child: Text('الكل')),
                  ...universities.map(
                    (u) => DropdownMenuItem(value: u, child: Text(u)),
                  ),
                ],
                onChanged: (v) => setState(() {
                  _selectedUniversity = v;
                  _selectedStudent = null;
                }),
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedSpecialization,
                hint: Text('التخصص', style: TextStyle(fontSize: 11.sp)),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: null, child: Text('الكل')),
                  ...specializations.map(
                    (s) => DropdownMenuItem(value: s, child: Text(s)),
                  ),
                ],
                onChanged: (v) => setState(() {
                  _selectedSpecialization = v;
                  _selectedStudent = null;
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
