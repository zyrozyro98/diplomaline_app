import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';
import '../../core/constants/enums.dart';

final problemPermissionsProvider = StreamProvider((ref) {
  return ref.watch(settingsRepositoryProvider).getProblemPermissions();
});

class ProblemPermissionsScreen extends ConsumerStatefulWidget {
  const ProblemPermissionsScreen({super.key});

  @override
  ConsumerState<ProblemPermissionsScreen> createState() =>
      _ProblemPermissionsScreenState();
}

class _ProblemPermissionsScreenState
    extends ConsumerState<ProblemPermissionsScreen> {
  UserRole _selectedRole = UserRole.communication;
  Map<String, List<String>>? _stagedPermissions;
  bool _hasChanges = false;

  @override
  Widget build(BuildContext context) {
    final permissionsAsync = ref.watch(problemPermissionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('إدارة صلاحيات البلاغات'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: [
          if (_hasChanges)
            TextButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ التغييرات'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                textStyle: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          SizedBox(width: 16.w),
        ],
      ),
      body: permissionsAsync.when(
        data: (perms) {
          // Initialize staging if null
          if (_stagedPermissions == null) {
            _stagedPermissions = Map.of(perms);
            // Ensure lists are mutable
            for (var key in _stagedPermissions!.keys) {
              _stagedPermissions![key] = List.from(_stagedPermissions![key]!);
            }
          }

          final currentTypes = _stagedPermissions![_selectedRole.name] ?? [];

          return Column(
            children: [
              _buildRoleSelector(),
              _buildActionsBar(currentTypes),
              Expanded(child: _buildGroupedTypesList(currentTypes)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading permissions: $e')),
      ),
    );
  }

  Widget _buildRoleSelector() {
    final roles = UserRole.values.where((r) => r != UserRole.admin).toList();
    return Container(
      height: 80.h,
      color: Colors.white,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        itemCount: roles.length,
        separatorBuilder: (c, i) => SizedBox(width: 12.w),
        itemBuilder: (c, i) {
          final role = roles[i];
          final isSelected = role == _selectedRole;
          return FilterChip(
            label: Text(_getRoleArabic(role)),
            selected: isSelected,
            onSelected: (v) => setState(() => _selectedRole = role),
            selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.1),
            checkmarkColor: const Color(0xFF2563EB),
            labelStyle: TextStyle(
              color: isSelected ? const Color(0xFF2563EB) : Colors.blueGrey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          );
        },
      ),
    );
  }

  Widget _buildActionsBar(List<String> currentTypes) {
    final allSelected = currentTypes.length == ProblemType.values.length;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الصلاحيات المتاحة (${currentTypes.length})',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
              color: Colors.grey.shade700,
            ),
          ),
          TextButton(
            onPressed: () => _toggleAll(!allSelected),
            child: Text(allSelected ? 'إلغاء تحديد الكل' : 'تحديد الكل'),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedTypesList(List<String> currentTypes) {
    // Categorize
    final categories = {
      'الحضور والغياب': [
        ProblemType.attendance,
        ProblemType.lowAttendance,
        ProblemType.noAttendanceToday,
      ],
      'أكاديمي (واجبات واختبارات)': [
        ProblemType.homework,
        ProblemType.quiz,
        ProblemType.exam,
        ProblemType.missingGrade,
      ],
      'بيانات وتقنية': [
        ProblemType.platform,
        ProblemType.dataCorrection,
        ProblemType.withdrawnStudent,
        ProblemType.incorrectCredentials,
      ],
      'مالية وإخرى': [ProblemType.payment],
    };

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      children: categories.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Text(
                entry.key,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14.sp,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            ...entry.value.map(
              (type) => _buildPermissionTile(type, currentTypes),
            ),
            Divider(height: 32.h),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildPermissionTile(ProblemType type, List<String> currentTypes) {
    final isEnabled = currentTypes.contains(type.name);
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isEnabled
              ? const Color(0xFF2563EB).withValues(alpha: 0.3)
              : Colors.transparent,
        ),
      ),
      child: CheckboxListTile(
        title: Text(type.arabicName),
        subtitle: Text(
          type.name,
          style: TextStyle(fontSize: 10.sp, color: Colors.grey),
        ),
        value: isEnabled,
        activeColor: const Color(0xFF2563EB),
        onChanged: (v) => _toggleType(type.name, v ?? false),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  void _toggleType(String typeName, bool enable) {
    if (_stagedPermissions == null) return;

    final roleKey = _selectedRole.name;
    final currentList = _stagedPermissions![roleKey] ?? [];

    setState(() {
      if (enable) {
        if (!currentList.contains(typeName)) currentList.add(typeName);
      } else {
        currentList.remove(typeName);
      }
      _stagedPermissions![roleKey] = currentList;
      _hasChanges = true;
    });
  }

  void _toggleAll(bool selectAll) {
    if (_stagedPermissions == null) return;

    final roleKey = _selectedRole.name;

    setState(() {
      if (selectAll) {
        // Add all
        _stagedPermissions![roleKey] = ProblemType.values
            .map((e) => e.name)
            .toList();
      } else {
        // Clear all
        _stagedPermissions![roleKey] = [];
      }
      _hasChanges = true;
    });
  }

  Future<void> _saveChanges() async {
    if (_stagedPermissions == null) return;

    try {
      // Loop through staged permissions and update changed roles
      // Optimization: Could filter only changed ones if we tracked diffs,
      // but looping roles is cheap (only ~6 roles).
      final repo = ref.read(settingsRepositoryProvider);

      for (var entry in _stagedPermissions!.entries) {
        await repo.updateProblemPermissions(entry.key, entry.value);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الصلاحيات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() => _hasChanges = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الحفظ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _getRoleArabic(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'المدير العام';
      case UserRole.preparation:
        return 'موظف التحضير';
      case UserRole.communication:
        return 'موظف التواصل';
      case UserRole.homework:
        return 'موظف الواجبات';
      case UserRole.exam:
        return 'موظف الاختبارات';
      case UserRole.dataManagement:
        return 'إدارة البيانات';
      case UserRole.accountant:
        return 'المحاسب';
    }
  }
}
