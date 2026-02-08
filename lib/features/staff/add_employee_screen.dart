import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/enums.dart';
import '../../models/user_model.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';

class AddEmployeeScreen extends ConsumerStatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  ConsumerState<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends ConsumerState<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _salaryController = TextEditingController(text: '0.0');

  UserRole _selectedRole = UserRole.preparation;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final employee = UserModel(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: AppUtils.normalizePhone(_phoneController.text.trim()),
        role: _selectedRole,
        status: 'active',
        createdAt: DateTime.now(),
        baseSalary: double.tryParse(_salaryController.text) ?? 0.0,
      );

      await ref
          .read(staffRepositoryProvider)
          .addStaff(employee, _passwordController.text);

      final currentUser = ref.read(authControllerProvider).value;
      if (currentUser != null) {
        await ref
            .read(logRepositoryProvider)
            .recordLog(
              actorId: currentUser.id,
              actorName: currentUser.name,
              action: 'إضافة موظف',
              details:
                  'تم إضافة الموظف ${employee.name} بصلاحية ${_getRoleLabel(_selectedRole)}',
            );
      }

      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'تم إضافة الموظف ${employee.name} بنجاح',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'خطأ في العملية: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'إضافة موظف جديد',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFF59E0B)),
                  SizedBox(height: 16.h),
                  const Text(
                    'جاري إنشاء الحساب والمزامنة...',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      'البيانات الشخصية',
                      Icons.person_outline,
                    ),
                    SizedBox(height: 16.h),
                    _buildFormCard([
                      _buildTextField(
                        controller: _nameController,
                        label: 'الاسم الكامل للموظف',
                        icon: Icons.badge_outlined,
                      ),
                      _buildTextField(
                        controller: _emailController,
                        label: 'البريد الإلكتروني المهني',
                        icon: Icons.alternate_email,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v != null && v.contains('@'))
                            ? null
                            : 'البريد غير صحيح',
                      ),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'رقم الهاتف',
                        icon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ]),

                    SizedBox(height: 32.h),
                    _buildSectionHeader(
                      'بيانات الأمان والراتب',
                      Icons.security_outlined,
                    ),
                    SizedBox(height: 16.h),
                    _buildFormCard([
                      _buildTextField(
                        controller: _passwordController,
                        label: 'كلمة المرور الأولية',
                        icon: Icons.lock_open_outlined,
                        isPassword: true,
                        validator: (v) => (v != null && v.length >= 6)
                            ? null
                            : 'كلمة المرور يجب أن تكون 6 خانات على الأقل',
                      ),
                      _buildTextField(
                        controller: _salaryController,
                        label: 'الراتب الأساسي (ر.س)',
                        icon: Icons.payments_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ]),

                    SizedBox(height: 32.h),
                    _buildSectionHeader(
                      'الدور الوظيفي والصلاحيات',
                      Icons.admin_panel_settings_outlined,
                    ),
                    SizedBox(height: 16.h),
                    _buildRoleSelector(),

                    SizedBox(height: 48.h),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF59E0B), size: 20.sp),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _roleTile(
            UserRole.preparation,
            'موظف التحضير',
            'مسؤول عن تسجيل غياب وحضور الطلاب',
          ),
          _roleTile(
            UserRole.exam,
            'موظف الاختبارات',
            'مسؤول عن إعداد ورفع نتائج الاختبارات',
          ),
          _roleTile(
            UserRole.homework,
            'موظف الواجبات',
            'مراجعة وتصحيح الواجبات المنزلية',
          ),
          _roleTile(
            UserRole.communication,
            'مسؤول التواصل',
            'الرد على استفسارات الطلاب وأولياء الأمور',
          ),
          _roleTile(
            UserRole.dataManagement,
            'إدارة البيانات',
            'إدخال وتعديل بيانات الطلاب والبرامج',
          ),
          _roleTile(
            UserRole.accountant,
            'المحاسب المالي',
            'إدارة المدفوعات والتقارير المالية',
          ),
        ],
      ),
    );
  }

  Widget _roleTile(UserRole role, String title, String subtitle) {
    bool isSelected = _selectedRole == role;
    return InkWell(
      onTap: () => setState(() => _selectedRole = role),
      child: Container(
        margin: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF59E0B).withValues(alpha: 0.05)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? const Color(0xFFF59E0B) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: RadioListTile<UserRole>(
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xFF1E293B) : Colors.black87,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
          ),
          value: role,
          groupValue: _selectedRole,
          activeColor: const Color(0xFFF59E0B),
          onChanged: (v) {
            if (v != null) setState(() => _selectedRole = v);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && _obscurePassword,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: 15.sp),
        validator:
            validator ??
            (v) => (v == null || v.isEmpty) ? 'هذا الحقل مطلوب' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.blueGrey.shade400,
            fontSize: 13.sp,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20.sp),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20.sp,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: const BorderSide(color: Color(0xFFF59E0B)),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60.h,
      child: ElevatedButton(
        onPressed: _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          elevation: 5,
          shadowColor: const Color(0xFF1E293B).withValues(alpha: 0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline),
            SizedBox(width: 8.w),
            Text(
              'اعتماد وإضافة الموظف',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  String _getRoleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'مدير';
      case UserRole.preparation:
        return 'تحضير';
      case UserRole.communication:
        return 'تواصل';
      case UserRole.dataManagement:
        return 'بيانات';
      case UserRole.homework:
        return 'واجبات';
      case UserRole.exam:
        return 'اختبارات';
      case UserRole.accountant:
        return 'محاسب';
    }
  }
}
