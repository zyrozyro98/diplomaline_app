import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../models/staff_request_model.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/app_utils.dart';
import 'submit_request_dialog.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'widgets/staff_attendance_widget.dart';
import 'widgets/header_attendance_button.dart';
import '../../features/notifications/notifications_screen.dart';
import '../chat/staff_chat_screen.dart';

class RequestsDashboard extends ConsumerStatefulWidget {
  const RequestsDashboard({super.key});

  @override
  ConsumerState<RequestsDashboard> createState() => _RequestsDashboardState();
}

class _RequestsDashboardState extends ConsumerState<RequestsDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).value;
    _isAdmin = user?.role == UserRole.admin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildPremiumHeader(context, ref, user, innerBoxIsScrolled),
            const SliverToBoxAdapter(child: StaffAttendanceWidget()),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF4338CA),
                    unselectedLabelColor: Colors.blueGrey,
                    indicatorColor: const Color(0xFF4338CA),
                    indicatorWeight: 3,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                    tabs: [
                      const Tab(text: 'طلباتي الشخصية'),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('صندوق الوارد'),
                            if (!_isAdmin) ...[
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.lock_rounded,
                                size: 12.sp,
                                color: const Color(0xFF94A3B8),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            const _MyRequestsTab(),
            _isAdmin ? const _IncomingRequestsTab() : _buildAccessDenied(),
          ],
        ),
      ),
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
      stretch: true,
      backgroundColor: const Color(0xFF4338CA),
      elevation: 0,
      forceElevated: innerBoxIsScrolled,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: const Icon(Icons.menu_open_rounded, color: Colors.white),
        ),
        onPressed: () {},
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: const Icon(Icons.add_task_rounded, color: Colors.white),
          ),
          onPressed: () => showDialog(
            context: context,
            builder: (c) => const SubmitRequestDialog(),
          ),
        ),
        SizedBox(width: 8.w),
        const HeaderAttendanceButton(),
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
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4F46E5), Color(0xFF312E81)],
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -40,
              child: Icon(
                Icons.mark_as_unread_rounded,
                size: 240.sp,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 100.h, 24.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'المكتب الإداري الذكي • Office',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'طلبات الموظفين والخدمات 📝',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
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

  Widget _buildAccessDenied() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.admin_panel_settings_outlined,
            size: 80.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(
            'صلاحيات محدودة',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          Text(
            'لا يمكنك عرض الطلبات الواردة لغيرك.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}

class _MyRequestsTab extends ConsumerWidget {
  const _MyRequestsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myRequestsAsync = ref.watch(myRequestsProvider);

    return myRequestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.post_add_rounded,
                  size: 64.sp,
                  color: Colors.grey.shade200,
                ),
                SizedBox(height: 16.h),
                Text(
                  'ابدأ بإرسال طلبك الأول للإدارة',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 14.sp),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.all(20.w),
          itemCount: requests.length,
          itemBuilder: (context, index) =>
              _RequestCard(request: requests[index], isEditable: false),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _IncomingRequestsTab extends ConsumerStatefulWidget {
  const _IncomingRequestsTab();

  @override
  ConsumerState<_IncomingRequestsTab> createState() =>
      _IncomingRequestsTabState();
}

class _IncomingRequestsTabState extends ConsumerState<_IncomingRequestsTab> {
  RequestStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final allRequestsAsync = ref.watch(allRequestsProvider);

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Row(
            children: [
              _filterChip(null, 'الكل'),
              _filterChip(RequestStatus.pending, 'المعلقة'),
              _filterChip(RequestStatus.approved, 'المقبولة'),
              _filterChip(RequestStatus.rejected, 'المرفوضة'),
            ],
          ),
        ),
        Expanded(
          child: allRequestsAsync.when(
            data: (requests) {
              final filtered = _filterStatus == null
                  ? requests
                  : requests.where((r) => r.status == _filterStatus).toList();
              if (filtered.isEmpty)
                return const Center(
                  child: Text('لا توجد طلبات واردة في هذا القسم'),
                );
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: filtered.length,
                itemBuilder: (context, index) =>
                    _RequestCard(request: filtered[index], isEditable: true),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(RequestStatus? status, String label) {
    final isSelected = _filterStatus == status;
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (v) => setState(() => _filterStatus = status),
        selectedColor: const Color(0xFF4338CA).withValues(alpha: 0.1),
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF4338CA) : const Color(0xFF64748B),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 11.sp,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
          side: BorderSide(
            color: isSelected ? const Color(0xFF4338CA) : Colors.grey.shade200,
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  final StaffRequestModel request;
  final bool isEditable;

  const _RequestCard({required this.request, required this.isEditable});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor = Colors.orange;
    String statusText = 'قيد المراجعة';
    switch (request.status) {
      case RequestStatus.approved:
        statusColor = Colors.green;
        statusText = 'تم القبول';
        break;
      case RequestStatus.rejected:
        statusColor = Colors.red;
        statusText = 'مرفوض';
        break;
      case RequestStatus.inProgress:
        statusColor = Colors.blue;
        statusText = 'قيد التنفيذ';
        break;
      default:
        break;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          leading: Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(_getIcon(request.type), color: statusColor),
          ),
          title: Text(
            _getTypeArabic(request.type),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
          ),
          subtitle: Text(
            '${request.requesterName} • ${DateFormat('MM/dd HH:mm').format(request.createdAt)}',
            style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
          ),
          trailing: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      request.details,
                      style: TextStyle(
                        height: 1.5,
                        color: const Color(0xFF1E293B),
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                  if (request.adminResponse != null) ...[
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Colors.indigo.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Text(
                        'الرد: ${request.adminResponse}',
                        style: TextStyle(
                          color: Colors.indigo.shade900,
                          fontSize: 12.sp,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                  if (isEditable &&
                      request.status == RequestStatus.pending) ...[
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _handleStatusApproval(
                              context,
                              ref,
                              RequestStatus.approved,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: const Text('موافقة'),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _handleStatusApproval(
                              context,
                              ref,
                              RequestStatus.rejected,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: const Text('رفض'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleStatusApproval(
    BuildContext context,
    WidgetRef ref,
    RequestStatus status,
  ) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          status == RequestStatus.approved ? 'قبول الطلب' : 'رفض الطلب',
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'أضف ملاحظاتك هنا...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(requestRepositoryProvider)
                  .updateRequestStatus(
                    request.id,
                    status,
                    response: controller.text.trim(),
                  );
              if (context.mounted) {
                Navigator.pop(c);
                AppUtils.showSnackBar(context, 'تم تحديث الطلب بنجاح');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: status == RequestStatus.approved
                  ? Colors.green
                  : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(RequestType type) {
    switch (type) {
      case RequestType.leave:
        return Icons.home_outlined;
      case RequestType.advancePayment:
        return Icons.currency_exchange_outlined;
      case RequestType.salaryIssue:
        return Icons.wallet_outlined;
      case RequestType.technicalSupport:
        return Icons.support_rounded;
      case RequestType.supplies:
        return Icons.inventory_2_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  String _getTypeArabic(RequestType type) {
    switch (type) {
      case RequestType.leave:
        return 'إجازة';
      case RequestType.advancePayment:
        return 'سلفة مالية';
      case RequestType.salaryIssue:
        return 'استفسار مالي';
      case RequestType.technicalSupport:
        return 'دعم فني';
      case RequestType.supplies:
        return 'طلب مستلزمات';
      default:
        return 'أخرى';
    }
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this.child);
  final Widget child;

  @override
  double get minExtent => 48.h;
  @override
  double get maxExtent => 48.h;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
