import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/feature_providers.dart';
import '../../models/user_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SalaryManagementScreen extends ConsumerStatefulWidget {
  const SalaryManagementScreen({super.key});

  @override
  ConsumerState<SalaryManagementScreen> createState() =>
      _SalaryManagementScreenState();
}

class _SalaryManagementScreenState
    extends ConsumerState<SalaryManagementScreen> {
  String _searchQuery = '';
  UserRole? _selectedRole;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'إدارة الرواتب والأجور',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        actions: [
          IconButton(
            icon: const Icon(Icons.trending_up, color: Colors.green),
            tooltip: 'زيادة رواتب جماعية',
            onPressed: () => _showBulkUpdateDialog(context, ref),
          ),
        ],
      ),
      body: staffAsync.when(
        data: (staffList) {
          if (staffList.isEmpty) return _buildEmptyState();

          final filteredList = staffList.where((employee) {
            final matchesSearch =
                employee.name.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                employee.email.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                );
            final matchesRole =
                _selectedRole == null || employee.role == _selectedRole;
            return matchesSearch && matchesRole;
          }).toList();

          final totalPayroll = staffList.fold(
            0.0,
            (sum, item) => sum + item.baseSalary,
          );
          final avgSalary = staffList.isEmpty
              ? 0.0
              : totalPayroll / staffList.length;

          return Column(
            children: [
              _buildHeaderStats(totalPayroll, avgSalary, staffList.length),
              _buildSearchBar(),
              _buildRoleFilters(),
              Expanded(
                child: filteredList.isEmpty
                    ? _buildNoResults()
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) => _SalaryEmployeeCard(
                          employee: filteredList[index],
                          onEdit: () => _showEditSalaryDialog(
                            context,
                            ref,
                            filteredList[index],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFF59E0B)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildHeaderStats(double total, double avg, int count) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Row(
        children: [
          _buildStatBox(
            'إجمالي الأجور',
            '${total.toStringAsFixed(0)}',
            Icons.account_balance_wallet,
            Colors.indigo,
          ),
          SizedBox(width: 12.w),
          _buildStatBox(
            'متوسط الراتب',
            '${avg.toStringAsFixed(0)}',
            Icons.analytics,
            Colors.teal,
          ),
          SizedBox(width: 12.w),
          _buildStatBox(
            'القوى العاملة',
            '$count',
            Icons.badge,
            Colors.blueGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(height: 8.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.blueGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'البحث عن موظف...',
          prefixIcon: const Icon(Icons.search, color: Color(0xFFF59E0B)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16.w),
        ),
      ),
    );
  }

  Widget _buildRoleFilters() {
    return Container(
      height: 60.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip(null, 'الكل'),
          ...UserRole.values.map(
            (role) => _filterChip(role, _getRoleName(role)),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(UserRole? role, String label) {
    final isSelected = _selectedRole == role;
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (v) => setState(() => _selectedRole = v ? role : null),
        selectedColor: const Color(0xFFF59E0B).withValues(alpha: 0.1),
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFF64748B),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.money_off, size: 64.sp, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          const Text(
            'لا يوجد موظفين مسجلين',
            style: TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Text(
        'لا توجد نتائج تطابق بحثك',
        style: TextStyle(color: Colors.grey.shade600),
      ),
    );
  }

  void _showEditSalaryDialog(
    BuildContext context,
    WidgetRef ref,
    UserModel employee,
  ) {
    final controller = TextEditingController(
      text: employee.baseSalary.toString(),
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تعديل راتب ${employee.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'الراتب الأساسي (ر.س)',
            prefixIcon: Icon(Icons.money),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newSalary =
                  double.tryParse(controller.text) ?? employee.baseSalary;
              await ref
                  .read(staffRepositoryProvider)
                  .updateSalary(employee.id, newSalary);

              final currentUser = ref.read(authControllerProvider).value;
              if (currentUser != null) {
                await ref
                    .read(logRepositoryProvider)
                    .recordLog(
                      actorId: currentUser.id,
                      actorName: currentUser.name,
                      action: 'تعديل راتب',
                      details:
                          'تغيير راتب الموظف ${employee.name} إلى $newSalary ر.س',
                    );
              }
              if (context.mounted) {
                Navigator.pop(context);
                AppUtils.showSnackBar(context, 'تم تحديث الراتب بنجاح');
              }
            },
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  void _showBulkUpdateDialog(BuildContext context, WidgetRef ref) {
    final percentController = TextEditingController(text: '5');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('زيادة رواتب جماعية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('سيتم تطبيق زيادة مئوية على جميع الموظفين الحاليين.'),
            SizedBox(height: 16.h),
            TextField(
              controller: percentController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'نسبة الزيادة (%)',
                suffixText: '%',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              final percent = double.tryParse(percentController.text) ?? 0.0;
              if (percent <= 0) return;

              final staff = ref.read(staffListProvider).value ?? [];
              for (var employee in staff) {
                final newSalary = employee.baseSalary * (1 + (percent / 100));
                await ref
                    .read(staffRepositoryProvider)
                    .updateSalary(employee.id, newSalary);
              }

              final currentUser = ref.read(authControllerProvider).value;
              if (currentUser != null) {
                await ref
                    .read(logRepositoryProvider)
                    .recordLog(
                      actorId: currentUser.id,
                      actorName: currentUser.name,
                      action: 'زيادة رواتب جماعية',
                      details: 'تمت زيادة رواتب جميع الموظفين بنسبة $percent%',
                    );
              }

              if (context.mounted) {
                Navigator.pop(context);
                AppUtils.showSnackBar(
                  context,
                  'تمت الزيادة الجماعية بنجاح لكل الموظفين',
                );
              }
            },
            child: const Text(
              'تطبيق الزيادة',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _getRoleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'مدير';
      case UserRole.preparation:
        return 'تحضير';
      case UserRole.communication:
        return 'تواصل';
      case UserRole.homework:
        return 'واجبات';
      case UserRole.exam:
        return 'اختبارات';
      case UserRole.dataManagement:
        return 'بيانات';
      case UserRole.accountant:
        return 'محاسب';
    }
  }
}

class _SalaryEmployeeCard extends StatelessWidget {
  final UserModel employee;
  final VoidCallback onEdit;

  const _SalaryEmployeeCard({required this.employee, required this.onEdit});

  @override
  Widget build(BuildContext context) {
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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25.r,
            backgroundColor: const Color(0xFFF1F5F9),
            child: Text(
              employee.name[0],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                Text(
                  _getRoleLabel(employee.role),
                  style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${employee.baseSalary.toStringAsFixed(0)} ر.س',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16.sp,
                  color: const Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4.h),
              InkWell(
                onTap: onEdit,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'تعديل',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: const Color(0xFFF59E0B),
                      fontWeight: FontWeight.bold,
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

  String _getRoleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'المدير العام';
      case UserRole.preparation:
        return 'موظف التحضير';
      case UserRole.communication:
        return 'مسؤول التواصل';
      case UserRole.homework:
        return 'مصحح الواجبات';
      case UserRole.exam:
        return 'مسؤول الاختبارات';
      case UserRole.dataManagement:
        return 'إدارة البيانات';
      case UserRole.accountant:
        return 'محاسب';
    }
  }
}
