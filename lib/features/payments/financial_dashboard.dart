import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/payment_model.dart';
import '../../models/student_model.dart';
import '../../models/problem_model.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/app_utils.dart';

// Provider for daily payments
final dailyPaymentsProvider = StreamProvider.family((ref, DateTime date) {
  return ref.read(paymentRepositoryProvider).getDailyPayments(date);
});

class FinancialDashboard extends ConsumerStatefulWidget {
  const FinancialDashboard({super.key});

  @override
  ConsumerState<FinancialDashboard> createState() => _FinancialDashboardState();
}

class _FinancialDashboardState extends ConsumerState<FinancialDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildSliverHeader(context, user, innerBoxIsScrolled),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                PreferredSize(
                  preferredSize: Size.fromHeight(48.h),
                  child: Container(
                    color: const Color(0xFFF1F5F9),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: const Color(0xFF0F172A),
                      unselectedLabelColor: const Color(0xFF64748B),
                      indicatorColor: const Color(0xFF0F172A),
                      indicatorWeight: 3,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.sp,
                      ),
                      tabs: const [
                        Tab(text: 'الملخص'),
                        Tab(text: 'المعاملات'),
                        Tab(text: 'غير الدافعين'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _FinancialSummaryTab(selectedMonth: _selectedMonth),
            _TransactionsTab(selectedMonth: _selectedMonth),
            _UnpaidStudentsTab(selectedMonth: _selectedMonth),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverHeader(
    BuildContext context,
    dynamic user,
    bool innerBoxIsScrolled,
  ) {
    return SliverAppBar(
      expandedHeight: 180.h,
      pinned: true,
      backgroundColor: const Color(0xFF1E293B),
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month_rounded, color: Colors.white),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedMonth,
              firstDate: DateTime(2025),
              lastDate: DateTime.now(),
              helpText: 'اختر الشهر',
            );
            if (picked != null) {
              setState(() => _selectedMonth = picked);
            }
          },
        ),
        SizedBox(width: 20.w),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 80.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'نظام الإدارة المالية • Financial Hub',
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '${DateFormat('MMMM yyyy', 'ar').format(_selectedMonth)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinancialSummaryTab extends ConsumerWidget {
  final DateTime selectedMonth;
  const _FinancialSummaryTab({required this.selectedMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);

    // Better to use watchPaymentsRange if available
    final monthPaymentsAsync = ref.watch(
      StreamProvider(
        (ref) => ref
            .read(paymentRepositoryProvider)
            .watchPaymentsRange(startOfMonth, endOfMonth),
      ),
    );

    return monthPaymentsAsync.when(
      data: (payments) {
        final total = payments.fold(0.0, (sum, p) => sum + p.amount);
        return ListView(
          padding: EdgeInsets.all(24.w),
          children: [
            _summaryCard(
              'إجمالي المحصل',
              '${total.toStringAsFixed(2)} ر.س',
              Icons.account_balance_wallet_rounded,
              Colors.green,
            ),
            SizedBox(height: 16.h),
            _summaryCard(
              'عدد العمليات',
              '${payments.length}',
              Icons.swap_horiz_rounded,
              Colors.blue,
            ),
            SizedBox(height: 24.h),
            Text(
              'التحصيل حسب البنك',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
            ),
            SizedBox(height: 12.h),
            _bankStats(payments),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خطأ في تحميل البيانات: $e')),
    );
  }

  Widget _summaryCard(String label, String val, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(width: 20.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                val,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bankStats(List<PaymentModel> payments) {
    final Map<PaymentMethod, double> stats = {};
    for (var p in payments) {
      stats[p.paymentMethod] = (stats[p.paymentMethod] ?? 0.0) + p.amount;
    }

    return Column(
      children: PaymentMethod.values.map((m) {
        final amount = stats[m] ?? 0.0;
        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              Text(
                _getBankName(m),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${amount.toStringAsFixed(2)} ر.س',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _getBankName(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.alRajhi:
        return 'بنك الراجحي';
      case PaymentMethod.alinma:
        return 'بنك الإنماء';
      case PaymentMethod.alJazira:
        return 'بنك الجزيرة';
    }
  }
}

class _TransactionsTab extends ConsumerWidget {
  final DateTime selectedMonth;
  const _TransactionsTab({required this.selectedMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final monthPaymentsAsync = ref.watch(
      StreamProvider(
        (ref) => ref
            .read(paymentRepositoryProvider)
            .watchPaymentsRange(startOfMonth, endOfMonth),
      ),
    );

    return monthPaymentsAsync.when(
      data: (list) {
        if (list.isEmpty)
          return const Center(child: Text('لا توجد عمليات لهذا الشهر'));
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: list.length,
          itemBuilder: (c, i) => _PaymentTile(payment: list[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final PaymentModel payment;
  const _PaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: Icon(
              Icons.receipt_long_rounded,
              color: Colors.green,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.studentName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.sp,
                  ),
                ),
                Text(
                  DateFormat('yyyy/MM/dd HH:mm').format(payment.paymentDate),
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '${payment.amount} ر.س',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.green,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnpaidStudentsTab extends ConsumerWidget {
  final DateTime selectedMonth;
  const _UnpaidStudentsTab({required this.selectedMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentsListProvider(''));
    final startOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final monthPaymentsAsync = ref.watch(
      StreamProvider(
        (ref) => ref
            .read(paymentRepositoryProvider)
            .watchPaymentsRange(startOfMonth, endOfMonth),
      ),
    );

    return studentsAsync.when(
      data: (allStudents) {
        return monthPaymentsAsync.when(
          data: (payments) {
            final paidIds = payments.map((p) => p.studentId).toSet();
            final unpaid = allStudents
                .where(
                  (s) =>
                      !paidIds.contains(s.id) &&
                      s.status == StudentStatus.active,
                )
                .toList();

            if (unpaid.isEmpty)
              return _buildEmpty('جميع الطلاب مسددين لهذا الشهر ✨');

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    children: [
                      Text(
                        'طالب لم يسددوا',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => _sendReport(context, ref, unpaid),
                        icon: const Icon(Icons.send_rounded),
                        label: const Text('إرسال بلاغ للموظف'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade900,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: unpaid.length,
                    itemBuilder: (c, i) => _UnpaidTile(student: unpaid[i]),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('خطأ: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }

  Widget _buildEmpty(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 64.sp,
            color: Colors.green.withValues(alpha: 0.2),
          ),
          SizedBox(height: 16.h),
          Text(
            msg,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _sendReport(
    BuildContext context,
    WidgetRef ref,
    List<StudentModel> list,
  ) async {
    final ok = await AppUtils.showConfirmDialog(
      context,
      'إرسال بلاغ مالي',
      'سيتم إرسال قائمة بـ ${list.length} طالب لم يسددوا إلى موظف التواصل لفحص الحالات.',
    );
    if (ok != true) return;

    final user = ref.read(authControllerProvider).value;
    final problem = ProblemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      reportedBy: user?.name ?? 'المحاسب',
      isGroupAlert: true,
      type: ProblemType.payment,
      description:
          'قائمة بالطلاب المتعثرين في السداد لشهر ${DateFormat('MMMM yyyy', 'ar').format(selectedMonth)}',
      status: ProblemStatus.open,
      priority: ProblemPriority.medium,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await ref.read(problemRepositoryProvider).reportProblem(problem);
    await ref
        .read(problemRepositoryProvider)
        .saveReportData(problem.id, list.map((s) => s.id).toList());

    AppUtils.showSnackBar(context, 'تم إرسال البلاغ بنجاح');
  }
}

class _UnpaidTile extends StatelessWidget {
  final StudentModel student;
  const _UnpaidTile({required this.student});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange.shade50,
          child: Text(
            student.name[0],
            style: const TextStyle(color: Colors.orange),
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${student.university} - ${student.specialization}'),
        trailing: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final PreferredSizeWidget _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(context, shrinkOffset, overlapsContent) => _tabBar;
  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
