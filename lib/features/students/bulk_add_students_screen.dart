import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/student_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/utils/app_utils.dart';

class BulkAddStudentsScreen extends ConsumerStatefulWidget {
  const BulkAddStudentsScreen({super.key});

  @override
  ConsumerState<BulkAddStudentsScreen> createState() =>
      _BulkAddStudentsScreenState();
}

class _BulkAddStudentsScreenState extends ConsumerState<BulkAddStudentsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namesController = TextEditingController();
  final _phonesController = TextEditingController();
  final _usernamesController = TextEditingController();
  final _passwordsController = TextEditingController();

  String? _selectedUniversity;
  String? _selectedSpecialization;
  String? _selectedBatch;
  bool _isLoading = false;

  @override
  void dispose() {
    _namesController.dispose();
    _phonesController.dispose();
    _usernamesController.dispose();
    _passwordsController.dispose();
    super.dispose();
  }

  Future<void> _processBulkAdd() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUniversity == null || _selectedSpecialization == null) {
      AppUtils.showSnackBar(
        context,
        'يرجى اختيار الجامعة والتخصص',
        isError: true,
      );
      return;
    }

    final names = _namesController.text
        .trim()
        .split('\n')
        .where((s) => s.isNotEmpty)
        .toList();
    final phones = _phonesController.text
        .trim()
        .split('\n')
        .where((s) => s.isNotEmpty)
        .toList();
    final usernames = _usernamesController.text
        .trim()
        .split('\n')
        .where((s) => s.isNotEmpty)
        .toList();
    final passwords = _passwordsController.text
        .trim()
        .split('\n')
        .where((s) => s.isNotEmpty)
        .toList();

    int count = names.length;
    final lengths = [phones.length, usernames.length, passwords.length];

    // Find min length to avoid index out of bounds, but warn if mismatch
    int minCount = count;
    for (var l in lengths) {
      if (l < minCount) minCount = l;
    }

    if (minCount == 0) {
      AppUtils.showSnackBar(
        context,
        'يرجى إدخال بيانات صحيحة وكاملة في جميع القوائم',
        isError: true,
      );
      return;
    }

    if (lengths.any((l) => l != count)) {
      final confirm = await AppUtils.showConfirmDialog(
        context,
        'تنبيه تعارض بيانات',
        'عدد الأسطر غير متساوي في جميع القوائم. سيتم إضافة $minCount طلاب فقط (العدد الأصغر). هل تريد الاستمرار؟',
      );
      if (confirm != true) return;
    }

    setState(() => _isLoading = true);

    try {
      // جلب رابط المنصة من بيانات الجامعة
      final platformUrl = await ref
          .read(settingsRepositoryProvider)
          .getUniversityUrl(_selectedUniversity!);

      final List<StudentModel> studentsToAdd = [];
      for (int i = 0; i < minCount; i++) {
        final phone = AppUtils.normalizePhone(phones[i].trim());

        studentsToAdd.add(
          StudentModel(
            id: const Uuid().v4(),
            name: names[i].trim(),
            phone: phone,
            university: _selectedUniversity!,
            specialization: _selectedSpecialization!,
            batch: _selectedBatch,
            email: '',
            platformUsername: usernames[i].trim(),
            platformPassword: passwords[i].trim(),
            createdAt: DateTime.now(),
            status: StudentStatus.active,
            platformUrl: platformUrl,
          ),
        );
      }

      await ref.read(studentRepositoryProvider).bulkAddStudents(studentsToAdd);

      final currentUser = ref.read(authControllerProvider).value;
      if (currentUser != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: currentUser.id,
              actorName: currentUser.name,
              action: 'إضافة طلاب بالجملة',
              details: 'تم إضافة $minCount طالب إلى $_selectedUniversity',
            );
      }

      if (mounted) {
        AppUtils.showSnackBar(context, 'تم إضافة $minCount طالب بنجاح!');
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('إضافة طلاب بالجملة'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStepTitle('1. المعلومات الأكاديمية المشتركة'),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: universitiesAsync.when(
                            data: (list) => DropdownButtonFormField<String>(
                              decoration: _inputDecoration(
                                'الجامعة',
                                Icons.school_outlined,
                              ),
                              value: _selectedUniversity,
                              items: list
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedUniversity = v),
                              validator: (v) => v == null ? 'مطلوب' : null,
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (e, _) => const Text('خطأ'),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: specializationsAsync.when(
                            data: (list) => DropdownButtonFormField<String>(
                              decoration: _inputDecoration(
                                'التخصص',
                                Icons.book_outlined,
                              ),
                              value: _selectedSpecialization,
                              items: list
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedSpecialization = v),
                              validator: (v) => v == null ? 'مطلوب' : null,
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (e, _) => const Text('خطأ'),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: batchesAsync.when(
                            data: (list) => DropdownButtonFormField<String>(
                              decoration: _inputDecoration(
                                'الدفعة',
                                Icons.groups_outlined,
                              ),
                              value: _selectedBatch,
                              items: list
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedBatch = v),
                            ),
                            loading: () => const LinearProgressIndicator(),
                            error: (e, _) => const Text('خطأ'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),
                    _buildStepTitle('2. قوائم بيانات الطلاب (كل سطر طالب)'),
                    SizedBox(height: 16.h),
                    _buildBulkField(
                      _namesController,
                      'قائمة الأسماء',
                      'أدخل الأسماء هنا...',
                    ),
                    SizedBox(height: 16.h),
                    _buildBulkField(
                      _phonesController,
                      'قائمة أرقام الهاتف (بدون مفتاح الدولة)',
                      'مثال: 512345678',
                    ),
                    SizedBox(height: 16.h),
                    _buildBulkField(
                      _usernamesController,
                      'قائمة أسماء مستخدمي المنصة',
                      'أدخل أسماء المستخدمين هنا...',
                    ),
                    SizedBox(height: 16.h),
                    _buildBulkField(
                      _passwordsController,
                      'قائمة كلمات مرور المنصة',
                      'أدخل كلمات المرور هنا...',
                    ),
                    SizedBox(height: 40.h),
                    SizedBox(
                      width: double.infinity,
                      height: 60.h,
                      child: ElevatedButton(
                        onPressed: _processBulkAdd,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          elevation: 4,
                        ),
                        child: Text(
                          'إضافة جميع الطلاب',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      '* البيانات يتم ربطها حسب ترتيب الأسطر في كل قائمة.',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 11.sp),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStepTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF334155),
      ),
    );
  }

  Widget _buildBulkField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: Colors.indigo,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          maxLines: 5,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }
}
