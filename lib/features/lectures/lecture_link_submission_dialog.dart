import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/lecture_link_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';

class LectureLinkSubmissionDialog extends ConsumerStatefulWidget {
  const LectureLinkSubmissionDialog({super.key});

  @override
  ConsumerState<LectureLinkSubmissionDialog> createState() =>
      _LectureLinkSubmissionDialogState();
}

class _LectureLinkSubmissionDialogState
    extends ConsumerState<LectureLinkSubmissionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _linkController = TextEditingController();

  String? _selectedUniversity;
  String? _selectedSpecialization;
  bool _isLoading = false;

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUniversity == null || _selectedSpecialization == null) {
      AppUtils.showSnackBar(
        context,
        'يرجى اختيار الجامعة والتخصص لإكمال التوثيق',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authControllerProvider).value;
      if (user == null) return;

      final link = LectureLinkModel(
        id: const Uuid().v4(),
        university: _selectedUniversity!,
        specialization: _selectedSpecialization!,
        linkUrl: _linkController.text.trim(),
        sentBy: user.id,
        sentByName: user.name,
        createdAt: DateTime.now(),
        status: LectureLinkStatus.pending,
      );

      await ref.read(lectureLinkRepositoryProvider).sendLink(link);

      if (mounted) {
        Navigator.pop(context);
        AppUtils.showSnackBar(
          context,
          '✨ تم إرسال الرابط بنجاح للمراجعة والاعتماد',
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'حدث خطأ غير متوقع: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 400.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildStepTitle(
                      '1. تحديد المؤسسة التعليمية',
                      Icons.domain_rounded,
                    ),
                    SizedBox(height: 16.h),
                    universitiesAsync.when(
                      data: (unis) => _buildDropdown(
                        'اختر الجامعة',
                        _selectedUniversity,
                        unis,
                        (v) => setState(() => _selectedUniversity = v),
                        Icons.school_rounded,
                      ),
                      loading: () => _buildLoadingField(),
                      error: (e, _) =>
                          _buildErrorField('خطأ في تحميل الجامعات'),
                    ),
                    SizedBox(height: 12.h),
                    specializationsAsync.when(
                      data: (specs) => _buildDropdown(
                        'اختر التخصص الأكاديمي',
                        _selectedSpecialization,
                        specs,
                        (v) => setState(() => _selectedSpecialization = v),
                        Icons.history_edu_rounded,
                      ),
                      loading: () => _buildLoadingField(),
                      error: (e, _) =>
                          _buildErrorField('خطأ في تحميل التخصصات'),
                    ),
                    SizedBox(height: 24.h),
                    _buildStepTitle('2. تفاصيل المحاضرة', Icons.link_rounded),
                    SizedBox(height: 16.h),
                    TextFormField(
                      controller: _linkController,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: 'رابط المحاضرة المباشر',
                        hintText: 'https://...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        prefixIcon: const Icon(
                          Icons.link,
                          color: Color(0xFF2563EB),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'يرجى إدخال الرابط';
                        if (!v.startsWith('http'))
                          return 'يجب أن يبدأ بـ http أو https';
                        return null;
                      },
                    ),
                    SizedBox(height: 32.h),
                    _buildActions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.video_library_rounded, color: Colors.white, size: 32.sp),
            SizedBox(height: 8.h),
            Text(
              'توثيق رابط محاضرة جديدة',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: const Color(0xFF64748B)),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF475569),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    List<String> items,
    Function(String?) onChanged,
    IconData icon,
  ) {
    // Ensure value is present in items to avoid crash
    final safeValue = (value != null && items.contains(value)) ? value : null;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<String>(
        value: safeValue,
        decoration: InputDecoration(
          icon: Icon(icon, color: const Color(0xFF2563EB), size: 20.sp),
          border: InputBorder.none,
          labelText: label,
          labelStyle: TextStyle(fontSize: 12.sp, color: Colors.blueGrey),
        ),
        items: items
            .map(
              (u) => DropdownMenuItem(
                value: u,
                child: Text(
                  u,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildLoadingField() {
    return Container(
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: const Color(0xFF2563EB),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            'جاري التحديث...',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorField(String message) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.red.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 20),
          SizedBox(width: 10.w),
          Text(
            message,
            style: TextStyle(
              color: Colors.red,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.red,
              size: 20,
            ),
            onPressed: () => ref.invalidate(universitiesProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            child: Text(
              'إلغاء التوثيق',
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    height: 20.h,
                    width: 20.h,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'إرسال الرابط الآن',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
