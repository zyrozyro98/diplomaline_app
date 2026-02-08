import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/motivational_utils.dart';
import '../../core/utils/app_utils.dart';
import '../../models/student_model.dart';
import '../../models/problem_model.dart';
import '../../models/payment_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';
import '../../features/notifications/notifications_screen.dart';
import '../chat/staff_chat_screen.dart';
import 'widgets/staff_attendance_widget.dart';
import 'widgets/header_attendance_button.dart';
import '../../core/widgets/onboarding_overlay.dart';

class AccountantDashboard extends ConsumerStatefulWidget {
  const AccountantDashboard({super.key});

  @override
  ConsumerState<AccountantDashboard> createState() =>
      _AccountantDashboardState();
}

class _AccountantDashboardState extends ConsumerState<AccountantDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String? _selectedUniversity;
  String? _selectedSpecialization;
  int _selectedMonth = DateTime.now().month;
  String _paymentStatus = 'all'; // all, paid, unpaid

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
    final user = ref.watch(authControllerProvider).value;
    final paymentsAsync = ref.watch(monthlyPaymentsProvider);
    final studentsAsync = ref.watch(studentsListProvider(''));
    final problemsAsync = ref.watch(recentProblemsProvider);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                _buildPremiumHeader(context, ref, user, innerBoxIsScrolled),
                const SliverToBoxAdapter(child: StaffAttendanceWidget()),
                SliverToBoxAdapter(
                  child: _buildFinancialBrief(paymentsAsync, studentsAsync),
                ),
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
                          labelColor: const Color(0xFF2563EB),
                          unselectedLabelColor: const Color(0xFF64748B),
                          indicatorColor: const Color(0xFF2563EB),
                          indicatorWeight: 3,
                          tabs: const [
                            Tab(text: 'الطلاب والتحصيل'),
                            Tab(text: 'بانتظار التوثيق'),
                            Tab(text: 'سجل العمليات'),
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
            label: const Text(
              'تسجيل يدوي',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            icon: const Icon(Icons.add_card_rounded, color: Colors.white),
            backgroundColor: const Color(0xFF0F172A),
          ),
        ),
        if (user != null && !user.hasCompletedOnboarding)
          OnboardingOverlay(
            role: user.role,
            onComplete: () =>
                ref.read(authControllerProvider.notifier).completeOnboarding(),
            onSkip: () =>
                ref.read(authControllerProvider.notifier).completeOnboarding(),
          ),
      ],
    );
  }

  Widget _buildPremiumHeader(
    BuildContext context,
    WidgetRef ref,
    dynamic user,
    bool innerBoxIsScrolled,
  ) {
    return SliverAppBar(
      expandedHeight: 180.h,
      pinned: true,
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      actions: [
        const HeaderAttendanceButton(),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.logout_rounded,
          () => ref.read(authControllerProvider.notifier).signOut(),
        ),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.notifications_outlined,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const NotificationsScreen()),
          ),
        ),
        SizedBox(width: 8.w),
        _headerIcon(
          Icons.forum_outlined,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const StaffChatScreen()),
          ),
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
                  MotivationalUtils.getGreeting(user?.name ?? "المحاسب"),
                  style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  MotivationalUtils.getMotivationalMessage(UserRole.accountant),
                  style: TextStyle(
                    color: Colors.blueAccent.shade100,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildFinancialBrief(
    AsyncValue<List<PaymentModel>> payments,
    AsyncValue<List<StudentModel>> students,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Expanded(
            child: _briefCard(
              'محصل هذا الشهر',
              payments.when(
                data: (l) =>
                    '${l.where((p) => p.verifiedBy != null).fold(0.0, (sum, p) => sum + p.amount).toInt()} ر.س',
                loading: () => '...',
                error: (_, __) => '0',
              ),
              Colors.green,
              Icons.account_balance_wallet_rounded,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _briefCard(
              'عالق للتوثيق',
              payments.when(
                data: (l) =>
                    '${l.where((p) => p.verifiedBy == null).length} مدفوعات',
                loading: () => '...',
                error: (_, __) => '0',
              ),
              Colors.orange,
              Icons.pending_actions_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _briefCard(String label, String val, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16.sp,
              color: const Color(0xFF0F172A),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // TAB CONTENT BUILDERS (Using logic similar to FinancialManagementScreen)

  Widget _buildCollectionTab(
    AsyncValue<List<StudentModel>> studentsAsync,
    AsyncValue<List<PaymentModel>> paymentsAsync,
  ) {
    final uniAsync = ref.watch(universitiesProvider);
    final specAsync = ref.watch(specializationsProvider);

    return Column(
      children: [
        _buildSearchAndFilter(uniAsync, specAsync),
        Expanded(
          child: studentsAsync.when(
            data: (students) => paymentsAsync.when(
              data: (payments) {
                final filtered = students.where((s) {
                  // 1. Text Search
                  final mSearch =
                      s.name.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      s.phone.contains(_searchQuery);

                  // 2. University Filter
                  final mUni =
                      _selectedUniversity == null ||
                      s.university == _selectedUniversity;

                  // 3. Specialization Filter
                  final mSpec =
                      _selectedSpecialization == null ||
                      s.specialization == _selectedSpecialization;

                  // 4. Payment Status Filter (Checking against Selected Month)
                  // Find if the student has a VERIFIED payment in the selected month
                  final hasPaidInMonth = payments.any(
                    (p) =>
                        p.studentId == s.id &&
                        p.verifiedBy != null &&
                        p.paymentDate.month == _selectedMonth &&
                        p.paymentDate.year == DateTime.now().year,
                    // Assuming current year for simplicity, usually you'd select year too
                  );

                  bool mStatus = true;
                  if (_paymentStatus == 'paid') {
                    mStatus = hasPaidInMonth;
                  } else if (_paymentStatus == 'unpaid') {
                    mStatus = !hasPaidInMonth;
                  }

                  return mSearch && mUni && mSpec && mStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return _buildEmpty('لا توجد نتائج مطابقة لبحثك');
                }

                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 100.h),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final s = filtered[index];
                    // Check status specifically for UI indicator
                    final isPaid = payments.any(
                      (p) =>
                          p.studentId == s.id &&
                          p.verifiedBy != null &&
                          p.paymentDate.month == _selectedMonth &&
                          p.paymentDate.year == DateTime.now().year,
                    );

                    return _StudentRow(student: s, isPaid: isPaid);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter(
    AsyncValue<List<String>> uniAsync,
    AsyncValue<List<String>> specAsync,
  ) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'البحث الشامل (الاسم، الجوال...)',
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.blue),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Month Filter
                _dropdownButton<int>(
                  value: _selectedMonth,
                  items: List.generate(12, (i) => i + 1),
                  labelBuilder: (m) => 'شهر $m',
                  onChanged: (v) => setState(() => _selectedMonth = v!),
                  icon: Icons.calendar_month,
                ),
                SizedBox(width: 8.w),
                // Status Filter
                _dropdownButton<String>(
                  value: _paymentStatus,
                  items: ['all', 'paid', 'unpaid'],
                  labelBuilder: (s) {
                    if (s == 'paid') return 'تم السداد';
                    if (s == 'unpaid') return 'لم يتم السداد';
                    return 'جميع الحالات';
                  },
                  onChanged: (v) => setState(() => _paymentStatus = v!),
                  icon: Icons.filter_alt,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          // University & Specialization Filters (Horizontal Lists)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                uniAsync.maybeWhen(
                  data: (list) => Row(
                    children: [
                      _filterChip(
                        'الجامعة',
                        _selectedUniversity,
                        list,
                        (v) => setState(() => _selectedUniversity = v),
                      ),
                      SizedBox(width: 8.w),
                    ],
                  ),
                  orElse: () => const SizedBox(),
                ),
                specAsync.maybeWhen(
                  data: (list) => _filterChip(
                    'التخصص',
                    _selectedSpecialization,
                    list,
                    (v) => setState(() => _selectedSpecialization = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownButton<T>({
    required T value,
    required List<T> items,
    required String Function(T) labelBuilder,
    required Function(T?) onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          icon: Icon(icon, size: 16.sp, color: Colors.grey),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    labelBuilder(e),
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _filterChip(
    String hint,
    String? selected,
    List<String> options,
    Function(String?) onObj,
  ) {
    if (selected != null) {
      return ChoiceChip(
        label: Text(selected),
        selected: true,
        onSelected: (v) => onObj(null),
        selectedColor: Colors.blue.withOpacity(0.1),
        labelStyle: TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
          fontSize: 11.sp,
        ),
        avatar: const Icon(Icons.close, size: 14, color: Colors.blue),
      );
    }
    return PopupMenuButton<String>(
      itemBuilder: (c) =>
          options.map((e) => PopupMenuItem(value: e, child: Text(e))).toList(),
      onSelected: onObj,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          children: [
            Text(
              hint,
              style: TextStyle(color: Colors.grey, fontSize: 11.sp),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.keyboard_arrow_down, size: 16.sp, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTab(AsyncValue<List<PaymentModel>> payments) {
    return payments.when(
      data: (list) {
        final pending = list.where((p) => p.verifiedBy == null).toList();
        if (pending.isEmpty) return _buildEmpty('لا توجد عمليات معلقة');
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: pending.length,
          itemBuilder: (context, index) =>
              _PendingCard(payment: pending[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }

  Widget _buildHistoryTab(AsyncValue<List<PaymentModel>> payments) {
    return payments.when(
      data: (list) {
        if (list.isEmpty) return _buildEmpty('السجل فارغ');
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: list.length,
          itemBuilder: (context, index) => _HistoryCard(payment: list[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }

  Widget _buildProblemsTab(AsyncValue<List<ProblemModel>> problems) {
    return problems.when(
      data: (list) {
        final financial = list
            .where((p) => p.type == ProblemType.payment)
            .toList();
        if (financial.isEmpty) return _buildEmpty('لا توجد بلاغات حالياً');
        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: financial.length,
          itemBuilder: (context, index) =>
              _ProblemCard(problem: financial[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }

  Widget _buildEmpty(String msg) {
    return Center(
      child: Text(msg, style: const TextStyle(color: Colors.grey)),
    );
  }

  void _showManualPaymentDialog(BuildContext context) {
    showDialog(context: context, builder: (c) => const _ManualPaymentDialog());
  }
}

// INTERNAL WIDGETS

class _StudentRow extends ConsumerWidget {
  final StudentModel student;
  final bool isPaid;
  const _StudentRow({required this.student, required this.isPaid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: ListTile(
        onTap: () => _viewDetails(context, student),
        leading: CircleAvatar(
          backgroundColor: isPaid ? Colors.green.shade50 : Colors.red.shade50,
          child: Icon(
            isPaid ? Icons.check_circle : Icons.error_outline,
            color: isPaid ? Colors.green : Colors.red,
            size: 20,
          ),
        ),
        title: Text(
          student.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${student.university} | رصيد: ${student.balance.toInt()} ر.س',
          style: TextStyle(fontSize: 10.sp),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _reportProblem(context, ref),
              icon: const Icon(Icons.report_problem_outlined),
              color: Colors.orange,
              tooltip: 'إرسال بلاغ مالي',
            ),
            const Icon(Icons.chevron_left_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _reportProblem(BuildContext context, WidgetRef ref) {
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('إرسال بلاغ مالي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'بلاغ يخص الطالب: ${student.name}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'اكتب تفاصيل المشكلة المالية...',
                border: OutlineInputBorder(),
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
              if (descController.text.trim().isEmpty) return;
              final user = ref.read(authControllerProvider).value;
              if (user == null) return;

              final problem = ProblemModel(
                id: const Uuid().v4(),
                studentId: student.id,
                reportedBy: user.id,
                type: ProblemType.payment,
                description: descController.text.trim(),
                status: ProblemStatus.open,
                priority: ProblemPriority.medium,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                studentUniversity: student.university,
                studentSpecialization: student.specialization,
              );

              await ref.read(problemRepositoryProvider).reportProblem(problem);
              if (context.mounted) {
                Navigator.pop(c);
                AppUtils.showSnackBar(context, 'تم إرسال البلاغ بنجاح');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _viewDetails(BuildContext context, StudentModel s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      builder: (c) => _StudentSheet(student: s),
    );
  }
}

class _PendingCard extends ConsumerWidget {
  final PaymentModel payment;
  const _PendingCard({required this.payment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                payment.studentName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${payment.amount} ر.س',
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              if (payment.receiptUrl != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showReceipt(context, payment.receiptUrl!),
                    child: const Text('المرفق'),
                  ),
                ),
              if (payment.receiptUrl != null) SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _verify(context, ref, user?.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('توثيق العملية'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReceipt(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (c) => Dialog(child: AppUtils.imageFromProvider(url)),
    );
  }

  void _verify(BuildContext context, WidgetRef ref, String? uid) async {
    if (uid == null) return;
    final ok = await AppUtils.showConfirmDialog(
      context,
      'توثيق',
      'هل تريد اعتماد هذه الدفعة؟',
    );
    if (ok == true) {
      await ref.read(paymentRepositoryProvider).verifyPayment(payment.id, uid);
      AppUtils.showSnackBar(context, 'تم الاعتماد');
    }
  }
}

class _HistoryCard extends StatelessWidget {
  final PaymentModel payment;
  const _HistoryCard({required this.payment});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(payment.studentName),
      subtitle: Text(
        '${payment.amount} ر.s • ${DateFormat('MM/dd').format(payment.paymentDate)}',
      ),
      trailing: payment.verifiedBy != null
          ? const Icon(Icons.verified, color: Colors.green, size: 16)
          : const Icon(Icons.pending, color: Colors.grey, size: 16),
    );
  }
}

class _ProblemCard extends ConsumerWidget {
  final ProblemModel problem;
  const _ProblemCard({required this.problem});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          ),
        ],
        border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'بلاغ مالي',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                AppUtils.formatRelativeTime(problem.createdAt),
                style: TextStyle(fontSize: 9.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            problem.description,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
          ),
          const Divider(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _reply(context, ref),
              icon: const Icon(Icons.reply_rounded, size: 16),
              label: const Text('معالجة المشكلة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _reply(BuildContext context, WidgetRef ref) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حل البلاغ المالي'),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب تفاصيل الإجراء المتخذ...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (c.text.isEmpty) return;
              await ref
                  .read(problemRepositoryProvider)
                  .updateProblemStatus(
                    problem.id,
                    ProblemStatus.resolved,
                    solution: c.text,
                  );
              if (context.mounted) {
                Navigator.pop(ctx);
                AppUtils.showSnackBar(context, 'تم إغلاق البلاغ بنجاح');
              }
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }
}

class _ManualPaymentDialog extends ConsumerStatefulWidget {
  const _ManualPaymentDialog();
  @override
  ConsumerState<_ManualPaymentDialog> createState() =>
      _ManualPaymentDialogState();
}

class _ManualPaymentDialogState extends ConsumerState<_ManualPaymentDialog> {
  final am = TextEditingController();
  StudentModel? selected;
  PaymentMethod m = PaymentMethod.alRajhi;
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final students = ref.watch(studentsListProvider(''));
    return AlertDialog(
      title: const Text('سداد يدوي'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          students.maybeWhen(
            data: (l) => Autocomplete<StudentModel>(
              optionsBuilder: (v) => l.where((s) => s.name.contains(v.text)),
              displayStringForOption: (o) => o.name,
              onSelected: (o) => setState(() => selected = o),
            ),
            orElse: () => const LinearProgressIndicator(),
          ),
          TextField(
            controller: am,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'المبلغ'),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: loading ? null : _submit,
          child: loading
              ? const CircularProgressIndicator()
              : const Text('حفظ'),
        ),
      ],
    );
  }

  void _submit() async {
    if (selected == null || am.text.isEmpty) return;
    setState(() => loading = true);
    final user = ref.read(authControllerProvider).value;
    final p = PaymentModel(
      id: const Uuid().v4(),
      studentId: selected!.id,
      studentName: selected!.name,
      amount: double.parse(am.text),
      paymentDate: DateTime.now(),
      verifiedBy: user?.id,
      paymentMethod: m,
      createdAt: DateTime.now(),
    );
    await ref.read(paymentRepositoryProvider).recordPayment(p);
    Navigator.pop(context);
    AppUtils.showSnackBar(context, 'تم التسجيل');
  }
}

class _StudentSheet extends ConsumerWidget {
  final StudentModel student;
  const _StudentSheet({required this.student});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(studentPaymentsProvider(student.id));
    return Container(
      height: 600.h,
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          Text(
            student.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _miniComm(
                Icons.chat_bubble_rounded,
                Colors.green,
                () => AppUtils.shareToWhatsApp(
                  phone: student.phone,
                  message: 'مرحباً ${student.name}، بخصوص مستحقاتك المالية...',
                ),
              ),
              SizedBox(width: 16.w),
              _miniComm(
                Icons.call_rounded,
                Colors.blue,
                () => AppUtils.makePhoneCall(student.phone),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text('إجمالي السداد: ${student.balance.toInt()} ر.س'),
          const Divider(),
          Expanded(
            child: payments.when(
              data: (l) => ListView.builder(
                itemCount: l.length,
                itemBuilder: (c, i) => ListTile(
                  title: Text('${l[i].amount} ر.س'),
                  subtitle: Text(
                    DateFormat('yyyy/MM/dd').format(l[i].paymentDate),
                  ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniComm(IconData i, Color c, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(i, color: c, size: 20.sp),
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
