import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';
import '../../core/constants/enums.dart';
import '../../models/user_model.dart';
import '../../core/utils/app_utils.dart';
import 'add_employee_screen.dart';

class StaffManagementScreen extends ConsumerStatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  ConsumerState<StaffManagementScreen> createState() =>
      _StaffManagementScreenState();
}

class _StaffManagementScreenState extends ConsumerState<StaffManagementScreen> {
  String _searchQuery = '';
  UserRole? _selectedRole;
  final TextEditingController _searchController = TextEditingController();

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
          'إدارة الموظفين',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTopStats(staffAsync),
          _buildSearchBar(),
          Expanded(
            child: staffAsync.when(
              data: (staff) {
                final filteredStaff = staff.where((s) {
                  final matchesSearch =
                      s.name.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      s.email.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      );
                  final matchesRole =
                      _selectedRole == null || s.role == _selectedRole;
                  return matchesSearch && matchesRole;
                }).toList();

                if (filteredStaff.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  itemCount: filteredStaff.length,
                  itemBuilder: (context, index) => _StaffCard(
                    employee: filteredStaff[index],
                    onEdit: () => _editStaff(filteredStaff[index]),
                    onDelete: () => _confirmDelete(filteredStaff[index]),
                    onStatusToggle: () => _toggleStatus(filteredStaff[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF59E0B),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => const AddEmployeeScreen()),
        ),
        icon: const Icon(Icons.person_add_alt_1, color: Color(0xFF1E293B)),
        label: const Text(
          'إضافة موظف',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTopStats(AsyncValue<List<UserModel>> staffAsync) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: staffAsync.maybeWhen(
        data: (staff) {
          final totalSalary = staff.fold<double>(
            0,
            (sum, item) => sum + item.baseSalary,
          );
          final activeCount = staff.where((s) => s.status == 'active').length;

          return Row(
            children: [
              _buildStatItem(
                'إجمالي الموظفين',
                staff.length.toString(),
                Icons.people_outline,
                Colors.blue,
              ),
              SizedBox(width: 12.w),
              _buildStatItem(
                'نشط حالياً',
                activeCount.toString(),
                Icons.check_circle_outline,
                Colors.green,
              ),
              SizedBox(width: 12.w),
              _buildStatItem(
                'متوسط الرواتب',
                staff.isEmpty
                    ? '0'
                    : (totalSalary / staff.length).toStringAsFixed(0),
                Icons.payments_outlined,
                Colors.orange,
              ),
            ],
          );
        },
        orElse: () => const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18.sp),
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
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'البحث بالاسم أو البريد الإلكتروني...',
          prefixIcon: const Icon(Icons.search, color: Color(0xFFF59E0B)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: const BorderSide(color: Color(0xFFF59E0B)),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search_outlined,
            size: 80.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(
            _searchQuery.isEmpty
                ? 'لا يوجد موظفين مسجلين حالياً'
                : 'لم يتم العثور على نتائج للبحث',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية حسب الدور الوظيفي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('الكل'),
              leading: Radio<UserRole?>(
                value: null,
                groupValue: _selectedRole,
                onChanged: (v) {
                  setState(() => _selectedRole = v);
                  Navigator.pop(context);
                },
              ),
            ),
            ...UserRole.values.map(
              (role) => ListTile(
                title: Text(_getRoleLabel(role)),
                leading: Radio<UserRole?>(
                  value: role,
                  groupValue: _selectedRole,
                  onChanged: (v) {
                    setState(() => _selectedRole = v);
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleStatus(UserModel employee) async {
    final newStatus = employee.status == 'active' ? 'inactive' : 'active';
    try {
      await ref
          .read(staffRepositoryProvider)
          .updateStaff(employee.copyWith(status: newStatus));
      AppUtils.showSnackBar(context, 'تم تحديث حالة الموظف بنجاح');
    } catch (e) {
      AppUtils.showSnackBar(context, 'فشل تحديث الحالة', isError: true);
    }
  }

  Future<void> _confirmDelete(UserModel employee) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل أنت متأكد من حذف الموظف ${employee.name}؟ هذا الإجراء سيحذف السجلات فقط ولا يحذف حساب الدخول.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(staffRepositoryProvider).deleteStaff(employee.id);
        AppUtils.showSnackBar(context, 'تم حذف الموظف بنجاح');
      } catch (e) {
        AppUtils.showSnackBar(context, 'فشل حذف الموظف', isError: true);
      }
    }
  }

  void _editStaff(UserModel employee) {
    // Show a dialog to update salary or name
    final nameController = TextEditingController(text: employee.name);
    final salaryController = TextEditingController(
      text: employee.baseSalary.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل بيانات الموظف'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: salaryController,
              decoration: const InputDecoration(labelText: 'الراتب الأساسي'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              final newSalary =
                  double.tryParse(salaryController.text) ?? employee.baseSalary;

              if (newName.isNotEmpty) {
                try {
                  await ref
                      .read(staffRepositoryProvider)
                      .updateStaff(
                        employee.copyWith(name: newName, baseSalary: newSalary),
                      );
                  Navigator.pop(context);
                  AppUtils.showSnackBar(context, 'تم تحديث البيانات بنجاح');
                } catch (e) {
                  AppUtils.showSnackBar(
                    context,
                    'فشل تحديث البيانات',
                    isError: true,
                  );
                }
              }
            },
            child: const Text('حفظ'),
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

class _StaffCard extends StatelessWidget {
  final UserModel employee;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onStatusToggle;

  const _StaffCard({
    required this.employee,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = employee.status == 'active';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onEdit,
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                _buildAvatar(isActive),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              employee.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: const Color(0xFF1E293B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusBadge(isActive),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        employee.email,
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          _buildInfoBadge(
                            _getRoleLabel(employee.role),
                            Colors.indigo,
                          ),
                          SizedBox(width: 8.w),
                          _buildInfoBadge(
                            '${employee.baseSalary} ر.س',
                            Colors.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildActionMenu(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(bool isActive) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 28.r,
          backgroundColor: const Color(0xFFF1F5F9),
          child: Text(
            employee.name.isNotEmpty ? employee.name[0] : '?',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFF59E0B),
            ),
          ),
        ),
        Positioned(
          right: 2,
          bottom: 2,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: isActive ? Colors.green : Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: (isActive ? Colors.green : Colors.red).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        isActive ? 'نشط' : 'معطل',
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.blueGrey),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'status') {
          onStatusToggle();
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: Icon(Icons.edit, size: 20),
            title: Text('تعديل البيانات'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'status',
          child: ListTile(
            leading: Icon(
              employee.status == 'active'
                  ? Icons.block
                  : Icons.check_circle_outline,
              size: 20,
            ),
            title: Text(
              employee.status == 'active' ? 'تعطيل الحساب' : 'تفعيل الحساب',
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline, color: Colors.red, size: 20),
            title: Text('حذف الموظف', style: TextStyle(color: Colors.red)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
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
