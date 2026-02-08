import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../core/utils/app_utils.dart';
import '../../providers/feature_providers.dart';
import 'report_service.dart';

class ReportsDashboard extends ConsumerStatefulWidget {
  const ReportsDashboard({super.key});

  @override
  ConsumerState<ReportsDashboard> createState() => _ReportsDashboardState();
}

class _ReportsDashboardState extends ConsumerState<ReportsDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('مركز التقارير والتحليلات'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'استخراج التقارير'),
            Tab(text: 'نظرة تحليلية'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildReportsTab(), _buildAnalyticsTab()],
      ),
    );
  }

  Widget _buildReportsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateSelector(),
          SizedBox(height: 24.h),
          Text(
            'تقارير العمليات اليومية',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 12.h),
          _reportCard(
            title: 'التقرير اليومي الشامل',
            desc: 'يتضمن جميع تحركات النظام والأنشطة لهذا اليوم',
            icon: Icons.assignment_rounded,
            color: Colors.indigo,
            onTap: _generateDailyReport,
          ),
          _reportCard(
            title: 'كشف الحضور والغياب',
            desc: 'بيانات حضور الطلاب وتوقيت تحضيرهم',
            icon: Icons.how_to_reg_rounded,
            color: Colors.blue,
            onTap: _generateAttendanceReport,
          ),
          _reportCard(
            title: 'التقرير المالي اليومي',
            desc: 'ملخص التحويلات المالية والمدفوعات المستلمة',
            icon: Icons.payments_rounded,
            color: Colors.green,
            onTap: _generateFinancialReport,
          ),
          SizedBox(height: 24.h),
          Text(
            'تقارير إدارية وأداء',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 12.h),
          _reportCard(
            title: 'أداء الموظفين',
            desc: 'إحصائيات إنجاز المهام لكل موظف',
            icon: Icons.badge_rounded,
            color: Colors.orange,
            onTap: _generateEmployeePerformanceReport,
          ),
          _reportCard(
            title: 'تقارير المشكلات والبلاغات',
            desc: 'سجل البلاغات المفتوحة والتم حلها',
            icon: Icons.report_problem_rounded,
            color: Colors.red,
            onTap: _generateProblemsReport,
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    final revenueByUni = ref.watch(revenueByUniversityProvider);
    final staffPerf = ref.watch(staffPerformanceProvider);
    final logsAsync = ref.watch(recentLogsProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          _buildHeroStats(),
          SizedBox(height: 24.h),
          _analyticsBox(
            title: 'نشاط النظام اليوم (عدد العمليات)',
            child: logsAsync.when(
              data: (logs) {
                final todayLogs = logs
                    .where((l) => l.timestamp.day == DateTime.now().day)
                    .length;
                return Column(
                  children: [
                    Text(
                      '$todayLogs عمليات تم تسجيلها اليوم',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: LinearProgressIndicator(
                        value: (todayLogs / 50).clamp(
                          0.0,
                          1.0,
                        ), // Capacity demo
                        minHeight: 10,
                        backgroundColor: Colors.indigo.withValues(alpha: 0.05),
                        valueColor: const AlwaysStoppedAnimation(
                          Colors.indigoAccent,
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('خطأ في تحميل النشاط'),
            ),
          ),
          SizedBox(height: 16.h),
          _analyticsBox(
            title: 'توزيع الإيرادات حسب الجامعة',
            child: revenueByUni.when(
              data: (data) => _buildMiniBarChart(data),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Error loading chart'),
            ),
          ),
          SizedBox(height: 16.h),
          _analyticsBox(
            title: 'نشاط الموظفين (أعلى إنجاز)',
            child: staffPerf.when(
              data: (data) => _buildPerformanceList(data),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Error loading data'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStats() {
    final students = ref.watch(studentsListProvider(''));
    final revenue = ref.watch(totalRevenueProvider);
    final tasksCount = ref.watch(activeTasksCountProvider);
    final problemsAsync = ref.watch(recentProblemsProvider);

    return Column(
      children: [
        Row(
          children: [
            _heroStatCard(
              'إجمالي الطلاب',
              students.maybeWhen(
                data: (l) => l.length.toString(),
                orElse: () => '...',
              ),
              Colors.blue,
              Icons.people_outline,
            ),
            SizedBox(width: 12.w),
            _heroStatCard(
              'الإيرادات الكلية',
              revenue.maybeWhen(
                data: (v) => '${v.toInt()}\$',
                orElse: () => '...',
              ),
              Colors.green,
              Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            _heroStatCard(
              'المهام النشطة',
              tasksCount.maybeWhen(
                data: (v) => v.toString(),
                orElse: () => '...',
              ),
              Colors.orange,
              Icons.assignment_turned_in_outlined,
            ),
            SizedBox(width: 12.w),
            _heroStatCard(
              'البلاغات المسجلة',
              problemsAsync.maybeWhen(
                data: (l) => l.length.toString(),
                orElse: () => '...',
              ),
              Colors.red,
              Icons.bug_report_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroStatCard(String label, String val, Color color, IconData icon) {
    return Expanded(
      child: Container(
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
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    val,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.sp,
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16.w),
        leading: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          desc,
          style: TextStyle(fontSize: 11.sp, color: Colors.grey),
        ),
        trailing: _isGenerating && title.contains('اليومي')
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_rounded, color: Colors.grey),
        onTap: _isGenerating ? null : onTap,
      ),
    );
  }

  Widget _analyticsBox({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }

  Widget _buildMiniBarChart(Map<String, double> data) {
    if (data.isEmpty) return const Text('لا توجد بيانات كافية');
    final max = data.values.fold(1.0, (m, e) => e > m ? e : m);
    return Column(
      children: data.entries
          .map(
            (e) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key, style: TextStyle(fontSize: 11.sp)),
                      Text(
                        '${e.value.toInt()}\$',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  LinearProgressIndicator(
                    value: e.value / max,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: const AlwaysStoppedAnimation(Colors.blueAccent),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildPerformanceList(Map<String, int> data) {
    if (data.isEmpty) return const Text('لا توجد بيانات موظفين');
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      children: sorted
          .take(5)
          .map(
            (e) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Colors.orange.shade50,
                child: const Icon(Icons.person, color: Colors.orange),
              ),
              title: Text(
                e.key,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
              trailing: Text(
                '${e.value} مهمة',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  // LOGIC

  Future<void> _generateDailyReport() async {
    setState(() => _isGenerating = true);
    try {
      final logs = await ref
          .read(logRepositoryProvider)
          .getLogsByDate(_selectedDate)
          .first;
      if (logs.isEmpty) throw 'لا توجد سجلات لهذا اليوم';
      final records = logs
          .map(
            (l) => {
              'name': l.actorName,
              'university': l.action,
              'status': l.details,
              'time': DateFormat('HH:mm').format(l.timestamp),
            },
          )
          .toList();
      await ReportService.generateDailyReport(
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        records: records,
      );
      if (mounted) AppUtils.showSnackBar(context, 'تم تصدير التقرير بنجاح');
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateAttendanceReport() async {
    setState(() => _isGenerating = true);
    try {
      final attendanceList = await ref
          .read(attendanceRepositoryProvider)
          .getDailyAttendance(_selectedDate)
          .first;
      if (attendanceList.isEmpty) throw 'لا توجد سجلات حضور';
      final headers = ['معرف الطالب', 'التاريخ', 'الحالة', 'وقت التسجيل'];
      final data = attendanceList
          .map(
            (a) => [
              a.studentId,
              DateFormat('yyyy-MM-dd').format(a.date),
              a.status.name,
              DateFormat('HH:mm').format(a.date),
            ],
          )
          .toList();
      await ReportService.generateExcelReport(
        reportTitle: 'Student Attendance',
        headers: headers,
        data: data,
        fileName: 'Attendance_${DateFormat('yyyyMMdd').format(_selectedDate)}',
      );
      if (mounted) AppUtils.showSnackBar(context, 'تم التصدير بنجاح');
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateFinancialReport() async {
    setState(() => _isGenerating = true);
    try {
      final payments = await ref
          .read(paymentRepositoryProvider)
          .getDailyPayments(_selectedDate)
          .first;
      if (payments.isEmpty) throw 'لا توجد عمليات دفع';
      final headers = ['الطالب', 'المبلغ', 'الوسيلة', 'التاريخ', 'الموثق'];
      final data = payments
          .map(
            (p) => [
              p.studentName,
              p.amount.toString(),
              p.paymentMethod.name,
              DateFormat('yyyy-MM-dd HH:mm').format(p.paymentDate),
              p.verifiedBy ?? '-',
            ],
          )
          .toList();
      await ReportService.generateExcelReport(
        reportTitle: 'Financial Report',
        headers: headers,
        data: data,
        fileName: 'Finance_${DateFormat('yyyyMMdd').format(_selectedDate)}',
      );
      if (mounted) AppUtils.showSnackBar(context, 'تم التصدير بنجاح');
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateEmployeePerformanceReport() async {
    setState(() => _isGenerating = true);
    try {
      final performance = await ref
          .read(staffRepositoryProvider)
          .getStaffPerformance()
          .first;
      final headers = ['اسم الموظف', 'عدد المهام المكتملة'];
      final data = performance.entries
          .map((e) => [e.key, e.value.toString()])
          .toList();
      await ReportService.generateExcelReport(
        reportTitle: 'Staff Performance',
        headers: headers,
        data: data,
        fileName:
            'Staff_Performance_${DateFormat('yyyyMM').format(DateTime.now())}',
      );
      if (mounted) AppUtils.showSnackBar(context, 'تم التصدير بنجاح');
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateProblemsReport() async {
    setState(() => _isGenerating = true);
    try {
      final problems = await ref
          .read(problemRepositoryProvider)
          .getRecentProblems()
          .first;
      final headers = ['الوصف', 'النوع', 'الحالة', 'الأولوية', 'التاريخ'];
      final data = problems
          .map(
            (p) => [
              p.description,
              p.type.name,
              p.status.name,
              p.priority.name,
              DateFormat('yyyy-MM-dd').format(p.createdAt),
            ],
          )
          .toList();
      await ReportService.generateExcelReport(
        reportTitle: 'Problems Report',
        headers: headers,
        data: data,
        fileName: 'Problems_Audit',
      );
      if (mounted) AppUtils.showSnackBar(context, 'تم التصدير بنجاح');
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Widget _buildDateSelector() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.date_range, color: Colors.blueAccent),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تاريخ التقرير المختار',
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                ),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', 'ar').format(_selectedDate),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final pick = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
              );
              if (pick != null) setState(() => _selectedDate = pick);
            },
            child: const Text('تغيير'),
          ),
        ],
      ),
    );
  }
}
