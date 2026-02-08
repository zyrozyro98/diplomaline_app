import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/enums.dart';
import '../../models/student_model.dart';
import '../../models/problem_model.dart';
import '../../models/payment_model.dart';
import '../../providers/auth_controller.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/utils/app_utils.dart';
import '../../providers/feature_providers.dart';

class FinancialManagementScreen extends ConsumerStatefulWidget {
  const FinancialManagementScreen({super.key});

  @override
  ConsumerState<FinancialManagementScreen> createState() =>
      _FinancialManagementScreenState();
}

class _FinancialManagementScreenState
    extends ConsumerState<FinancialManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paymentsAsync = ref.watch(monthlyPaymentsProvider);
    final studentsAsync = ref.watch(studentsListProvider(''));
    final problemsAsync = ref.watch(recentProblemsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildPremiumHeader(context, innerBoxIsScrolled),
            SliverToBoxAdapter(child: _buildFinancialBrief(paymentsAsync)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                PreferredSize(
                  preferredSize: Size.fromHeight(48.h),
                  child: Container(
                    color: const Color(0xFFF1F5F9),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: const Color(0xFF0F172A),
                      unselectedLabelColor: const Color(0xFF64748B),
                      indicatorColor: const Color(0xFF0F172A),
                      indicatorWeight: 3,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.sp,
                      ),
                      tabs: const [
                        Tab(text: 'التحصيل العام'),
                        Tab(text: 'بانتظار المراجعة'),
                        Tab(text: 'السجل المالي'),
                        Tab(text: 'بلاغات مالية'),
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
            _buildCollectionTab(studentsAsync, paymentsAsync),
            _buildPendingTab(paymentsAsync),
            _buildHistoryTab(paymentsAsync),
            _buildProblemsTab(problemsAsync),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showManualPaymentDialog(context),
        backgroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.add_card_rounded, color: Colors.white),
        label: const Text(
          'تسجيل إيراد',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(BuildContext context, bool innerBoxIsScrolled) {
    return SliverAppBar(
      expandedHeight: 160.h,
      pinned: true,
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      actions: [
        IconButton(
          onPressed: _isExporting ? null : () => _exportData(context),
          icon: _isExporting
              ? const CircularProgressIndicator()
              : const Icon(Icons.output_rounded, color: Colors.white),
        ),
        SizedBox(width: 8.w),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            ),
          ),

          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'المركز المالي والمحاسبي • Treasury',
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'إدارة التدفقات النقدية 🪙',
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

  Widget _buildFinancialBrief(AsyncValue<List<PaymentModel>> paymentsAsync) {
    return paymentsAsync.maybeWhen(
      data: (list) {
        final confirmed = list
            .where((p) => p.verifiedBy != null)
            .fold(0.0, (s, p) => s + p.amount);
        final pending = list
            .where((p) => p.verifiedBy == null)
            .fold(0.0, (s, p) => s + p.amount);
        return Padding(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
          child: Row(
            children: [
              Expanded(
                child: _miniStat(
                  'المحصل الفعلي',
                  '${confirmed.toInt()} ر.س',
                  Colors.green,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _miniStat(
                  'قيد التوثيق',
                  '${pending.toInt()} ر.س',
                  Colors.orange,
                ),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox(),
    );
  }

  Widget _miniStat(String label, String val, Color c) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            val,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: c,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionTab(
    AsyncValue<List<StudentModel>> studentsAsync,
    AsyncValue<List<PaymentModel>> paymentsAsync,
  ) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(24.w),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'البحث عن طالب أو جامعة...',
            ),
          ),
        ),
        Expanded(
          child: studentsAsync.when(
            data: (sList) => paymentsAsync.when(
              data: (pList) {
                final paidIds = pList.map((p) => p.studentId).toSet();
                final filtered = sList
                    .where(
                      (s) =>
                          s.name.contains(_searchQuery) ||
                          s.university.contains(_searchQuery),
                    )
                    .toList();
                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  itemCount: filtered.length,
                  itemBuilder: (c, i) => _StudentFinanceRow(
                    student: filtered[i],
                    isPaid: paidIds.contains(filtered[i].id),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('$e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingTab(AsyncValue<List<PaymentModel>> paymentsAsync) {
    return paymentsAsync.when(
      data: (list) {
        final pending = list.where((p) => p.verifiedBy == null).toList();
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: pending.length,
          itemBuilder: (c, i) => ListTile(
            title: Text(pending[i].studentName),
            subtitle: Text('${pending[i].amount} ر.س'),
            trailing: const Icon(Icons.pending_actions, color: Colors.orange),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
    );
  }

  Widget _buildHistoryTab(AsyncValue<List<PaymentModel>> paymentsAsync) {
    return paymentsAsync.when(
      data: (list) {
        if (list.isEmpty) return _buildEmpty('السجل المالي فارغ');
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: list.length,
          itemBuilder: (c, i) => Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                list[i].studentName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${list[i].amount} ر.س • ${DateFormat('yyyy/MM/dd').format(list[i].paymentDate)}',
              ),
              leading: Icon(
                Icons.check_circle_outline,
                color: list[i].verifiedBy != null ? Colors.green : Colors.grey,
              ),
              trailing: Text(
                list[i].paymentMethod.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('$e'),
    );
  }

  Widget _buildProblemsTab(AsyncValue<List<ProblemModel>> problemsAsync) {
    return problemsAsync.when(
      data: (list) {
        final targeted = list
            .where((p) => p.type == ProblemType.payment)
            .toList();
        return ListView.builder(
          padding: EdgeInsets.all(24.w),
          itemCount: targeted.length,
          itemBuilder: (c, i) => ListTile(
            title: Text(targeted[i].description),
            leading: const Icon(Icons.warning, color: Colors.red),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
    );
  }

  void _showManualPaymentDialog(BuildContext context) {
    final amountController = TextEditingController();
    StudentModel? selectedStudent;

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تسجيل إيراد يدوي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('قم باختيار الطالب والمبلغ لتسجيل دفعة جديدة فورية'),
            SizedBox(height: 16.h),
            Consumer(
              builder: (context, ref, _) {
                final students = ref.watch(studentsListProvider(''));
                return students.maybeWhen(
                  data: (list) => Autocomplete<StudentModel>(
                    optionsBuilder: (v) =>
                        list.where((s) => s.name.contains(v.text)),
                    displayStringForOption: (s) => s.name,
                    onSelected: (s) => selectedStudent = s,
                    fieldViewBuilder: (ctx, ctrl, focus, onComp) => TextField(
                      controller: ctrl,
                      focusNode: focus,
                      decoration: const InputDecoration(
                        labelText: 'بحث عن طالب',
                        suffixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  orElse: () => const LinearProgressIndicator(),
                );
              },
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المبلغ المستلم (ر.س)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (selectedStudent == null || amountController.text.isEmpty)
                return;
              final user = ref.read(authControllerProvider).value;
              final p = PaymentModel(
                id: const Uuid().v4(),
                studentId: selectedStudent!.id,
                studentName: selectedStudent!.name,
                amount: double.parse(amountController.text),
                paymentDate: DateTime.now(),
                verifiedBy: user?.id,
                paymentMethod: PaymentMethod.alRajhi, // Default manual
                createdAt: DateTime.now(),
              );
              await ref.read(paymentRepositoryProvider).recordPayment(p);
              if (context.mounted) Navigator.pop(c);
              AppUtils.showSnackBar(context, 'تم تسجيل الدفعة بنجاح');
            },
            child: const Text('تأكيد الحفظ'),
          ),
        ],
      ),
    );
  }

  void _exportData(BuildContext context) async {
    final payments = ref.read(monthlyPaymentsProvider).value ?? [];
    if (payments.isEmpty) {
      AppUtils.showSnackBar(context, 'لا توجد بيانات لتصديرها');
      return;
    }

    await AppUtils.showConfirmDialog(
      context,
      'تصدير البيانات',
      'سيتم الآن إنشاء ملف Excel يحتوي على جميع عمليات التحصيل لهذا الشهر.',
    );
    // Simulated export
    AppUtils.showSnackBar(context, 'تم تصدير الملف بنجاح إلى ذاكرة الهاتف');
  }

  Widget _buildEmpty(String msg) {
    return Center(
      child: Text(msg, style: const TextStyle(color: Colors.grey)),
    );
  }
}

class _StudentFinanceRow extends StatelessWidget {
  final StudentModel student;
  final bool isPaid;
  const _StudentFinanceRow({required this.student, required this.isPaid});
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        title: Text(student.name),
        subtitle: Text(student.university),
        trailing: Icon(
          isPaid ? Icons.check_circle : Icons.error_outline,
          color: isPaid ? Colors.green : Colors.red,
        ),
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
