import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/problem_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

enum AcademicAlertType { homework, exam }

class AcademicAlertDialog extends ConsumerStatefulWidget {
  final AcademicAlertType initialType;
  const AcademicAlertDialog({super.key, required this.initialType});

  @override
  ConsumerState<AcademicAlertDialog> createState() =>
      _AcademicAlertDialogState();
}

class _AcademicAlertDialogState extends ConsumerState<AcademicAlertDialog> {
  final _formKey = GlobalKey<FormState>();

  // Replaced controllers with state variables for dropdowns
  String? _selectedUniversity;
  String? _selectedSpecialization;

  final _detailsController = TextEditingController();

  late AcademicAlertType _selectedType;
  DateTime? _deadline;
  bool _isLoading = false;
  File? _selectedImage;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_deadline == null) {
      AppUtils.showSnackBar(
        context,
        'يرجى تحديد موعد ${_selectedType == AcademicAlertType.homework ? "التسليم" : "الامتحان"}',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageBase64;
      if (_selectedImage != null) {
        imageBase64 = await AppUtils.fileToBase64(_selectedImage!);
      }

      final currentUser = ref.read(authControllerProvider).value;

      final typeStr = _selectedType == AcademicAlertType.homework
          ? 'واجب جديد'
          : 'اختبار قادم';

      final description =
          '''
🚨 تنبيه $typeStr
الجامعة: $_selectedUniversity
التخصص: $_selectedSpecialization
الموعد: ${DateFormat('yyyy-MM-dd HH:mm').format(_deadline!)}
تفاصيل: ${_detailsController.text.trim()}
      ''';

      final problem = ProblemModel(
        id: const Uuid().v4(),
        studentId: 'general', // General alert to the department
        reportedBy: currentUser?.name ?? 'Attendance Staff',
        type: _selectedType == AcademicAlertType.homework
            ? ProblemType.homework
            : ProblemType.exam,
        description: description,
        status: ProblemStatus.open,
        priority: ProblemPriority.high,
        attachmentBase64: imageBase64,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(problemRepositoryProvider).reportProblem(problem);

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم إرسال التنبيه للفريق المختص بنجاح!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;

    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 50,
    );
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return AlertDialog(
      title: Text(
        _selectedType == AcademicAlertType.homework
            ? 'تنبيه عن واجب جديد'
            : 'تنبيه عن اختبار قادم',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toggle Type
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<AcademicAlertType>(
                      title: const Text('واجب', style: TextStyle(fontSize: 12)),
                      value: AcademicAlertType.homework,
                      groupValue: _selectedType,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<AcademicAlertType>(
                      title: const Text(
                        'اختبار',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: AcademicAlertType.exam,
                      groupValue: _selectedType,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                ],
              ),
              const Divider(),
              // University Dropdown
              universitiesAsync.when(
                data: (list) => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'اسم الجامعة',
                    prefixIcon: Icon(Icons.school_outlined),
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedUniversity,
                  items: list
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedUniversity = v),
                  validator: (v) => v == null ? 'مطلوب' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('خطأ: $e'),
              ),
              const SizedBox(height: 12),
              // Specialization Dropdown
              specializationsAsync.when(
                data: (list) => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'التخصص',
                    prefixIcon: Icon(Icons.class_outlined),
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedSpecialization,
                  items: list
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedSpecialization = v),
                  validator: (v) => v == null ? 'مطلوب' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('خطأ: $e'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDateTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'الموعد النهائي',
                    prefixIcon: Icon(Icons.event_available_outlined),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _deadline == null
                        ? 'حدد الوقت والتاريخ'
                        : DateFormat('yyyy-MM-dd HH:mm').format(_deadline!),
                    style: TextStyle(
                      color: _deadline == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detailsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'تفاصيل إضافية (اختياري)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              _buildImagePicker(),
            ],
          ),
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
            backgroundColor: _selectedType == AcademicAlertType.homework
                ? Colors.orange
                : Colors.red,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('إرسال التنبيه'),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return InkWell(
      onTap: _pickImage,
      child: Container(
        height: 120.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: _selectedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: Colors.grey,
                    size: 32.sp,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'إرفاق صورة (اختياري)',
                    style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.file(_selectedImage!, fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: InkWell(
                      onTap: () => setState(() => _selectedImage = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
