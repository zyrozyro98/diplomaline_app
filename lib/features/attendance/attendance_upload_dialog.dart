import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/utils/app_utils.dart';
import '../../models/attendance_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';

class AttendanceUploadDialog extends ConsumerStatefulWidget {
  final String studentId;
  final String studentName;
  const AttendanceUploadDialog({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  ConsumerState<AttendanceUploadDialog> createState() =>
      _AttendanceUploadDialogState();
}

class _AttendanceUploadDialogState
    extends ConsumerState<AttendanceUploadDialog> {
  File? _image;
  final _picker = ImagePicker();
  bool _isLoading = false;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (pickedFile != null) {
        setState(() => _image = File(pickedFile.path));
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'خطأ في فتح الكاميرا: $e',
          isError: true,
        );
      }
    }
  }

  Future<void> _submit() async {
    if (_image == null) {
      AppUtils.showSnackBar(
        context,
        'يرجى التقاط صورة إثبات الحضور أولاً 📸',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final currentUser = ref.read(authControllerProvider).value;

      final imageUrl = await repo.uploadAttendanceImage(
        _image!,
        widget.studentId,
      );

      final attendance = AttendanceModel(
        id: const Uuid().v4(),
        studentId: widget.studentId,
        employeeId: currentUser?.id ?? 'system',
        date: DateTime.now(),
        status: AttendanceStatus.present,
        imageUrl: imageUrl,
        notes: _notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      await repo.recordAttendance(attendance);

      if (currentUser != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: currentUser.id,
              actorName: currentUser.name,
              action: 'Attendance Recorded',
              details: 'Student: ${widget.studentName} (${widget.studentId})',
            );
      }

      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'تم تسجيل حضور ${widget.studentName} بنجاح ✨',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted)
        AppUtils.showSnackBar(context, 'خطأ في الإرسال: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 24.h),
                child: Column(
                  children: [
                    _buildStudentInfo(),
                    SizedBox(height: 24.h),
                    _buildImageSelector(),
                    SizedBox(height: 20.h),
                    _buildNotesField(),
                    SizedBox(height: 30.h),
                    _buildActions(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 24.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 32.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'توثيق الحضور والتحضير',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentInfo() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFDBEAFE),
            child: Text(
              widget.studentName[0],
              style: const TextStyle(
                color: Color(0xFF2563EB),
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
                  widget.studentName,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.sp,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'سيتم تسجيل حضور الطالب بشكل لحظي',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إثبات الحضور (صورة حية أو مستند)',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 12.h),
        if (_image == null)
          Row(
            children: [
              Expanded(
                child: _imageSourceBtn(
                  Icons.camera_enhance_rounded,
                  'التقاط صورة',
                  () => _pickImage(ImageSource.camera),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _imageSourceBtn(
                  Icons.photo_library_rounded,
                  'إرفاق من الاستوديو',
                  () => _pickImage(ImageSource.gallery),
                ),
              ),
            ],
          )
        else
          GestureDetector(
            onTap: () => setState(() => _image = null),
            child: Container(
              height: 200.h,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                image: DecorationImage(
                  image: FileImage(_image!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.r),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20.sp,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _imageSourceBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        height: 100.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF2563EB), size: 32.sp),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 2,
      style: TextStyle(fontSize: 13.sp),
      decoration: InputDecoration(
        hintText: 'أضف ملاحظات إضافية (اختياري)...',
        hintStyle: TextStyle(color: const Color(0xFF94A3B8), fontSize: 12.sp),
        prefixIcon: const Icon(Icons.notes_rounded, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildActions() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2563EB)),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: Text(
              'إلغاء',
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              elevation: 0,
            ),
            child: Text(
              'تأكيد وتسجيل الحضور',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.sp),
            ),
          ),
        ),
      ],
    );
  }
}
