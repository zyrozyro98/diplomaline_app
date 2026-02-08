import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../models/lecture_link_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../providers/auth_controller.dart';
import '../../core/utils/app_utils.dart';

class LectureLinksReviewScreen extends ConsumerStatefulWidget {
  const LectureLinksReviewScreen({super.key});

  @override
  ConsumerState<LectureLinksReviewScreen> createState() =>
      _LectureLinksReviewScreenState();
}

class _LectureLinksReviewScreenState
    extends ConsumerState<LectureLinksReviewScreen> {
  String? _selectedUniversity;
  String? _selectedSpecialization;
  LectureLinkStatus? _statusFilter = LectureLinkStatus.pending;

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(allLectureLinksProvider);
    final universitiesAsync = ref.watch(universitiesProvider);
    final specializationsAsync = ref.watch(specializationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          _buildFilters(universitiesAsync, specializationsAsync),
          Expanded(
            child: linksAsync.when(
              data: (links) {
                final filtered = links.where((link) {
                  if (_selectedUniversity != null &&
                      link.university != _selectedUniversity)
                    return false;
                  if (_selectedSpecialization != null &&
                      link.specialization != _selectedSpecialization)
                    return false;
                  if (_statusFilter != null && link.status != _statusFilter)
                    return false;
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 40.h),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _PremiumLinkCard(link: filtered[index]);
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFF2563EB)),
              ),
              error: (e, s) => Center(child: Text('Error loading links: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(
    AsyncValue<List<String>> universitiesAsync,
    AsyncValue<List<String>> specializationsAsync,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: universitiesAsync.maybeWhen(
                  data: (list) => _dropdownFilter(
                    'الجامعة',
                    _selectedUniversity,
                    list,
                    (v) => setState(() => _selectedUniversity = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: specializationsAsync.maybeWhen(
                  data: (list) => _dropdownFilter(
                    'التخصص',
                    _selectedSpecialization,
                    list,
                    (v) => setState(() => _selectedSpecialization = v),
                  ),
                  orElse: () => const SizedBox(),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusChip(null, 'الكل'),
                _statusChip(LectureLinkStatus.pending, 'قيد الانتظار'),
                _statusChip(LectureLinkStatus.approved, 'معتمد'),
                _statusChip(LectureLinkStatus.broken, 'لا يعمل'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownFilter(
    String hint,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint, style: TextStyle(fontSize: 11.sp)),
          isExpanded: true,
          items: [
            const DropdownMenuItem(value: null, child: Text('الكل')),
            ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _statusChip(LectureLinkStatus? status, String label) {
    final isSelected = _statusFilter == status;
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: choiceChip(
        label,
        isSelected,
        onSelected: (v) => setState(() => _statusFilter = status),
      ),
    );
  }

  Widget choiceChip(
    String label,
    bool selected, {
    required Function(bool) onSelected,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold),
      ),
      selected: selected,
      onSelected: onSelected,
      selectedColor: const Color(0xFF2563EB),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF64748B),
      ),
      backgroundColor: const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide.none,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.link_off_rounded,
            size: 64.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16.h),
          Text(
            'لا توجد روابط محاضرات قيد المراجعة حالياً',
            style: TextStyle(
              color: Colors.blueGrey,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'سيظهر أي رابط جديد يتم رفعه هنا',
            style: TextStyle(color: Colors.grey, fontSize: 10.sp),
          ),
        ],
      ),
    );
  }
}

class _PremiumLinkCard extends ConsumerStatefulWidget {
  final LectureLinkModel link;
  const _PremiumLinkCard({required this.link});

  @override
  ConsumerState<_PremiumLinkCard> createState() => _PremiumLinkCardState();
}

class _PremiumLinkCardState extends ConsumerState<_PremiumLinkCard> {
  bool _isProcessing = false;

  Future<void> _handleAction(LectureLinkStatus status) async {
    setState(() => _isProcessing = true);
    try {
      final user = ref.read(authControllerProvider).value;
      if (user == null) return;

      await ref
          .read(lectureLinkRepositoryProvider)
          .updateStatus(widget.link.id, status, validatorId: user.id);

      if (mounted) {
        AppUtils.showSnackBar(
          context,
          status == LectureLinkStatus.approved
              ? '✅ تم اعتماد الرابط وإرساله للطلاب'
              : '❌ تم تصنيف الرابط كمعطل',
        );
      }
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, 'خطأ: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoSection(),
          _buildLinkSection(),
          _buildActionSection(),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: _getStatusColor(widget.link.status).withOpacity(0.05),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: _getStatusColor(widget.link.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.school_rounded,
              color: _getStatusColor(widget.link.status),
              size: 20.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.link.university,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.sp,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  widget.link.specialization,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(widget.link.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _getStatusName(widget.link.status),
                  style: TextStyle(
                    color: _getStatusColor(widget.link.status),
                    fontSize: 8.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                DateFormat('HH:mm').format(widget.link.createdAt),
                style: TextStyle(
                  fontSize: 11.sp,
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

  Color _getStatusColor(LectureLinkStatus s) {
    switch (s) {
      case LectureLinkStatus.pending:
        return const Color(0xFF2563EB);
      case LectureLinkStatus.approved:
        return const Color(0xFF10B981);
      case LectureLinkStatus.broken:
        return Colors.redAccent;
    }
  }

  String _getStatusName(LectureLinkStatus s) {
    switch (s) {
      case LectureLinkStatus.pending:
        return 'قيد الانتظار';
      case LectureLinkStatus.approved:
        return 'معتمد';
      case LectureLinkStatus.broken:
        return 'لا يعمل';
    }
  }

  Widget _buildLinkSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.link_rounded,
                size: 14.sp,
                color: const Color(0xFF2563EB),
              ),
              SizedBox(width: 6.w),
              Text(
                'رابط المحاضرة:',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            widget.link.linkUrl,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF2563EB),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _actionBtn(
                  'نسخ الرابط',
                  Icons.copy_rounded,
                  Colors.grey.shade700,
                  () {
                    Clipboard.setData(ClipboardData(text: widget.link.linkUrl));
                    AppUtils.showSnackBar(context, 'تم نسخ الرابط بنجاح');
                  },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _actionBtn(
                  'فتح المتصفح',
                  Icons.open_in_browser_rounded,
                  const Color(0xFF2563EB),
                  () => launchUrl(
                    Uri.parse(widget.link.linkUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.sp, color: color),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSection() {
    if (_isProcessing) {
      return Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF2563EB)),
        ),
      );
    }

    if (widget.link.status != LectureLinkStatus.pending) {
      return const SizedBox(height: 12);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: Row(
        children: [
          Expanded(
            child: _modernBtn(
              'لا يعمل',
              Icons.broken_image_rounded,
              Colors.redAccent,
              () => _handleAction(LectureLinkStatus.broken),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            flex: 2,
            child: _modernBtn(
              'اعتماد ونشر',
              Icons.verified_rounded,
              const Color(0xFF10B981),
              () => _handleAction(LectureLinkStatus.approved),
              isPrimary: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernBtn(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16.sp),
      label: Text(
        label,
        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w900),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? color : Colors.white,
        foregroundColor: isPrimary ? Colors.white : color,
        elevation: 0,
        side: isPrimary ? null : BorderSide(color: color.withOpacity(0.2)),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }
}
