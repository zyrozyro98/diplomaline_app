import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/student_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';

import '../../core/utils/app_utils.dart';

class AddStudentScreen extends ConsumerStatefulWidget {
  final StudentModel? student;
  const AddStudentScreen({super.key, this.student});

  @override
  ConsumerState<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends ConsumerState<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pUserController = TextEditingController();
  final _pPassController = TextEditingController();
  final _balanceController = TextEditingController(text: '0.0');

  String? _selectedUniversity;
  String? _selectedSpecialization;
  String? _selectedBatch;

  bool _isLoading = false;
  StudentStatus _selectedStatus = StudentStatus.active;

  @override
  void initState() {
    super.initState();
    if (widget.student != null) {
      _nameController.text = widget.student!.name;
      _phoneController.text = widget.student!.phone;
      _pUserController.text = widget.student!.platformUsername;
      _pPassController.text = widget.student!.platformPassword;
      _balanceController.text = widget.student!.balance.toString();
      _selectedUniversity = widget.student!.university;
      _selectedSpecialization = widget.student!.specialization;
      _selectedBatch = widget.student!.batch;
      _selectedStatus = widget.student!.status;
    }
  }

  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pUserController.dispose();
    _pPassController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedUniversity == null || _selectedSpecialization == null) {
      AppUtils.showSnackBar(
        context,
        'يرجى اختيار الجامعة والتخصص',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone = AppUtils.normalizePhone(_phoneController.text.trim());

      // جلب رابط المنصة من بيانات الجامعة
      final platformUrl = await ref
          .read(settingsRepositoryProvider)
          .getUniversityUrl(_selectedUniversity!);

      final student = StudentModel(
        id: widget.student?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        phone: phone,
        university: _selectedUniversity!,
        specialization: _selectedSpecialization!,
        batch: _selectedBatch,
        email: '',
        platformUsername: _pUserController.text.trim(),
        platformPassword: _pPassController.text.trim(),
        balance: double.tryParse(_balanceController.text) ?? 0.0,
        createdAt: widget.student?.createdAt ?? DateTime.now(),
        status: _selectedStatus,
        platformUrl: platformUrl,
      );

      if (widget.student != null) {
        await ref.read(studentRepositoryProvider).updateStudent(student);
      } else {
        await ref.read(studentRepositoryProvider).addStudent(student);
      }

      final currentUser = ref.read(authControllerProvider).value;
      if (currentUser != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: currentUser.id,
              actorName: currentUser.name,
              action: widget.student != null ? 'تعديل طالب' : 'إضافة طالب',
              details: widget.student != null
                  ? 'تم تعديل بيانات الطالب ${student.name}'
                  : 'تم تسجيل الطالب ${student.name} من ${student.university}',
            );
      }

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم حفظ بيانات الطالب بنجاح');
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

  @override
  Widget build(BuildContext context) {
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);
    final batchesAsync = ref.watch(batchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.student != null ? 'تعديل بيانات طالب' : 'إضافة طالب جديد',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('المعلومات الشخصية'),
                    _buildTextField(
                      _nameController,
                      'الاسم الكامل',
                      Icons.person,
                    ),
                    _buildTextField(
                      _phoneController,
                      'رقم الجوال',
                      Icons.phone,
                      keyboardType: TextInputType.phone,
                      hint: 'مثال: 05xxxxxxx أو 966xxxxxxx',
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle('المعلومات الأكاديمية'),
                    // Universities Dropdown
                    universitiesAsync.when(
                      data: (list) => DropdownButtonFormField<String>(
                        decoration: _inputDecoration('الجامعة', Icons.school),
                        value: _selectedUniversity,
                        items: list
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedUniversity = v),
                        validator: (v) => v == null ? 'مطلوب' : null,
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('خطأ في تحميل الجامعات: $e'),
                    ),
                    const SizedBox(height: 16),
                    // Specializations Dropdown
                    specializationsAsync.when(
                      data: (list) => DropdownButtonFormField<String>(
                        decoration: _inputDecoration('التخصص', Icons.book),
                        value: _selectedSpecialization,
                        items: list
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedSpecialization = v),
                        validator: (v) => v == null ? 'مطلوب' : null,
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('خطأ في تحميل التخصصات: $e'),
                    ),
                    const SizedBox(height: 16),
                    // Batches Dropdown
                    batchesAsync.when(
                      data: (list) => DropdownButtonFormField<String>(
                        decoration: _inputDecoration('الدفعة', Icons.groups),
                        value: _selectedBatch,
                        items: list
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedBatch = v),
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('خطأ في تحميل الدفعات: $e'),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle('بيانات المنصة'),
                    _buildTextField(
                      _pUserController,
                      'اسم المستخدم',
                      Icons.login,
                    ),
                    _buildTextField(
                      _pPassController,
                      'كلمة المرور',
                      Icons.lock,
                      isPassword: false,
                    ),
                    if (widget.student != null) ...[
                      const SizedBox(height: 24),
                      _buildSectionTitle('حالة الطالب'),
                      DropdownButtonFormField<StudentStatus>(
                        decoration: _inputDecoration(
                          'الحالة',
                          Icons.info_outline,
                        ),
                        value: _selectedStatus,
                        items: StudentStatus.values
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(
                                  e == StudentStatus.active
                                      ? 'نشط'
                                      : e == StudentStatus.suspended
                                      ? 'موقف'
                                      : e == StudentStatus.graduated
                                      ? 'خريج'
                                      : 'منسحب',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedStatus = v!),
                      ),
                    ],
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text(
                          'حفظ بيانات الطالب',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: _inputDecoration(label, icon, hint: hint),
        validator:
            validator ??
            (value) => (value == null || value.isEmpty) ? 'مطلوب' : null,
      ),
    );
  }
}
