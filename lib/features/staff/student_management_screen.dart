import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diplomaline/core/widgets/custom_card.dart';
import 'package:diplomaline/models/student_model.dart';
import 'package:diplomaline/providers/feature_providers.dart';
import 'package:diplomaline/features/students/student_details_screen.dart';
import 'package:diplomaline/features/students/add_student_screen.dart';
import 'package:diplomaline/features/students/bulk_add_students_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:diplomaline/core/constants/enums.dart';

class StudentManagementScreen extends ConsumerStatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  ConsumerState<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState
    extends ConsumerState<StudentManagementScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  StudentStatus? _statusFilter;
  String? _universityFilter;
  String? _specializationFilter;
  String? _batchFilter;
  String _sortBy =
      'recent'; // recent, name_asc, name_desc, balance_desc, balance_asc

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StudentModel> _filterAndSort(List<StudentModel> students) {
    var filtered = students.where((s) {
      final matchesSearch = s.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesStatus = _statusFilter == null
          ? s.status != StudentStatus.withdrawn
          : s.status == _statusFilter;
      final matchesUni =
          _universityFilter == null || s.university == _universityFilter;
      final matchesSpec =
          _specializationFilter == null ||
          s.specialization == _specializationFilter;
      final matchesBatch = _batchFilter == null || s.batch == _batchFilter;
      return matchesSearch &&
          matchesStatus &&
          matchesUni &&
          matchesSpec &&
          matchesBatch;
    }).toList();

    switch (_sortBy) {
      case 'name_asc':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        filtered.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'balance_desc':
        filtered.sort((a, b) => b.balance.compareTo(a.balance));
        break;
      case 'balance_asc':
        filtered.sort((a, b) => a.balance.compareTo(b.balance));
        break;
      case 'recent':
      default:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    // Fetch all students to do client-side filtering/sorting for best UX
    final studentsAsync = ref.watch(studentsListProvider(''));
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('قاعدة بيانات الطلاب'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blueGrey.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_rounded),
            tooltip: 'إضافة بالجملة',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const BulkAddStudentsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const AddStudentScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              _buildSearchAndFilter(universitiesAsync, specializationsAsync),
              _buildActiveFilters(),
              Expanded(
                child: studentsAsync.when(
                  data: (students) {
                    final displayList = _filterAndSort(students);

                    if (displayList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 64.sp,
                              color: Colors.blueGrey.shade200,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لم يتم العثور على طلاب',
                              style: TextStyle(
                                color: Colors.blueGrey.shade400,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final student = displayList[index];
                        return _StudentListItem(student: student);
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(
    AsyncValue<List<String>> universitiesAsync,
    AsyncValue<List<String>> specializationsAsync,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blueGrey.shade100),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'ابحث بالاسم...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildFilterIcon(),
              const SizedBox(width: 8),
              _buildSortIcon(),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(null, 'الكل'),
                _buildFilterChip(StudentStatus.active, 'نشط'),
                _buildFilterChip(StudentStatus.suspended, 'موقف'),
                _buildFilterChip(StudentStatus.graduated, 'خريج'),
                _buildFilterChip(StudentStatus.withdrawn, 'منسحب'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(StudentStatus? status, String label) {
    final isSelected = _statusFilter == status;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (v) => setState(() => _statusFilter = status),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFF6366F1).withValues(alpha: 0.1),
        labelStyle: TextStyle(
          color: isSelected
              ? const Color(0xFF6366F1)
              : Colors.blueGrey.shade600,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? const Color(0xFF6366F1)
                : Colors.blueGrey.shade200,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterIcon() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueGrey.shade100),
      ),
      child: IconButton(
        icon: Icon(
          Icons.tune_rounded,
          color: _universityFilter != null
              ? const Color(0xFF6366F1)
              : Colors.blueGrey.shade600,
        ),
        onPressed: () => _showFilterBottomSheet(),
      ),
    );
  }

  Widget _buildSortIcon() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueGrey.shade100),
      ),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.sort_rounded),
        initialValue: _sortBy,
        onSelected: (v) => setState(() => _sortBy = v),
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'recent', child: Text('الأحدث أولاً')),
          const PopupMenuItem(value: 'name_asc', child: Text('الاسم (أ-ي)')),
          const PopupMenuItem(value: 'name_desc', child: Text('الاسم (ي-أ)')),
          const PopupMenuItem(
            value: 'balance_desc',
            child: Text('الرصيد (الأعلى)'),
          ),
          const PopupMenuItem(
            value: 'balance_asc',
            child: Text('الرصيد (الأقل)'),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    final universities = ref.read(universitiesProvider).value ?? [];
    final specializations = ref.read(specializationsProvider).value ?? [];
    final batches = ref.read(batchesProvider).value ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'تصفية حسب الجامعة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _buildUniChip(null, 'الكل'),
                  ...universities.map((uni) => _buildUniChip(uni, uni)),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'تصفية حسب التخصص',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _buildSpecChip(null, 'الكل'),
                  ...specializations.map((spec) => _buildSpecChip(spec, spec)),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'تصفية حسب الدفعة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _buildBatchChip(null, 'الكل'),
                  ...batches.map((batch) => _buildBatchChip(batch, batch)),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUniChip(String? uni, String label) {
    final isSelected = _universityFilter == uni;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) {
        setState(() => _universityFilter = uni);
        // Navigator.pop(context); // Don't pop to allow selecting spec too
      },
    );
  }

  Widget _buildSpecChip(String? spec, String label) {
    final isSelected = _specializationFilter == spec;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) {
        setState(() => _specializationFilter = spec);
        // Navigator.pop(context);
      },
    );
  }

  Widget _buildBatchChip(String? batch, String label) {
    final isSelected = _batchFilter == batch;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) {
        setState(() => _batchFilter = batch);
      },
    );
  }

  Widget _buildActiveFilters() {
    if (_searchQuery.isEmpty &&
        _statusFilter == null &&
        _universityFilter == null &&
        _specializationFilter == null &&
        _batchFilter == null)
      return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            'تصفية نشطة:',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400),
          ),
          const SizedBox(width: 8),
          if (_universityFilter != null)
            _buildActiveTag(
              _universityFilter!,
              () => setState(() => _universityFilter = null),
            ),
          if (_specializationFilter != null) ...[
            const SizedBox(width: 8),
            _buildActiveTag(
              _specializationFilter!,
              () => setState(() => _specializationFilter = null),
            ),
          ],
          if (_batchFilter != null) ...[
            const SizedBox(width: 8),
            _buildActiveTag(
              _batchFilter!,
              () => setState(() => _batchFilter = null),
            ),
          ],
          const Spacer(),
          TextButton(
            onPressed: () => setState(() {
              _searchQuery = '';
              _searchController.clear();
              _statusFilter = null;
              _universityFilter = null;
              _specializationFilter = null;
              _batchFilter = null;
            }),
            child: const Text(
              'مسح الكل',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTag(String label, VoidCallback onDelete) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, size: 14, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }
}

class _StudentListItem extends StatelessWidget {
  final StudentModel student;

  const _StudentListItem({required this.student});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) => StudentDetailsScreen(student: student),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade400, Colors.indigo.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.school,
                        size: 14,
                        color: Colors.blueGrey.shade400,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        student.university,
                        style: TextStyle(
                          color: Colors.blueGrey.shade500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${student.balance} ر.س',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: student.balance < 0
                        ? Colors.red
                        : Colors.green.shade700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                _buildStatusBadge(student.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(StudentStatus status) {
    Color color;
    String text;

    switch (status) {
      case StudentStatus.active:
        color = Colors.green;
        text = 'نشط';
        break;
      case StudentStatus.suspended:
        color = Colors.amber.shade700;
        text = 'موقف';
        break;
      case StudentStatus.graduated:
        color = Colors.indigo;
        text = 'خريج';
        break;
      case StudentStatus.withdrawn:
        color = Colors.red;
        text = 'منسحب';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
