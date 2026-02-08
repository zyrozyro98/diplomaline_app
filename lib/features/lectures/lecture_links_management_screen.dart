import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../models/lecture_link_model.dart';
import '../../core/constants/enums.dart';
import '../../providers/feature_providers.dart';
import '../../core/utils/app_utils.dart';

class LectureLinksManagementScreen extends ConsumerStatefulWidget {
  const LectureLinksManagementScreen({super.key});

  @override
  ConsumerState<LectureLinksManagementScreen> createState() =>
      _LectureLinksManagementScreenState();
}

class _LectureLinksManagementScreenState
    extends ConsumerState<LectureLinksManagementScreen> {
  String _searchQuery = '';
  LectureLinkStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(allLectureLinksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: linksAsync.when(
              data: (links) {
                final filtered = links.where((link) {
                  if (_statusFilter != null && link.status != _statusFilter) {
                    return false;
                  }
                  if (_searchQuery.isNotEmpty) {
                    final q = _searchQuery.toLowerCase();
                    return link.university.toLowerCase().contains(q) ||
                        link.specialization.toLowerCase().contains(q) ||
                        link.sentByName.toLowerCase().contains(q);
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _AdminLinkCard(link: filtered[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              labelText: 'بحث (الجامعة، التخصص، المرسل)',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<LectureLinkStatus>(
            value: _statusFilter,
            decoration: const InputDecoration(
              labelText: 'الحالة',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('الكل')),
              ...LectureLinkStatus.values.map(
                (s) =>
                    DropdownMenuItem(value: s, child: Text(_getStatusLabel(s))),
              ),
            ],
            onChanged: (v) => setState(() => _statusFilter = v),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(LectureLinkStatus status) {
    switch (status) {
      case LectureLinkStatus.pending:
        return 'قيد الانتظار';
      case LectureLinkStatus.approved:
        return 'موافق عليه';
      case LectureLinkStatus.broken:
        return 'معطل';
    }
  }
}

class _AdminLinkCard extends StatelessWidget {
  final LectureLinkModel link;
  const _AdminLinkCard({required this.link});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.link_rounded,
                    color: Colors.blue,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        link.university,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.sp,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        link.specialization,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: link.status),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => launchUrl(
                Uri.parse(link.linkUrl),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                link.linkUrl,
                style: TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                  fontSize: 12.sp,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _miniActionBtn(
                  context,
                  Icons.copy_rounded,
                  'نسخ الرابط',
                  Colors.blue.shade700,
                  () {
                    Clipboard.setData(ClipboardData(text: link.linkUrl));
                    AppUtils.showSnackBar(context, 'تم نسخ الرابط للحافظة');
                  },
                ),
                SizedBox(width: 8.w),
                _miniActionBtn(
                  context,
                  Icons.open_in_browser_rounded,
                  'المتصفح',
                  Colors.indigo,
                  () => launchUrl(
                    Uri.parse(link.linkUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'المرسل: ${link.sentByName}',
                  style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                ),
                const Spacer(),
                Text(
                  DateFormat('yyyy/MM/dd HH:mm').format(link.createdAt),
                  style: TextStyle(color: Colors.grey, fontSize: 10.sp),
                ),
              ],
            ),
            if (link.validationNote != null || link.validatedBy != null) ...[
              const Divider(),
              Text(
                'المدقق: ${link.validatedBy ?? "-"}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _miniActionBtn(
  BuildContext context,
  IconData icon,
  String label,
  Color color,
  VoidCallback onTap,
) {
  return Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.sp, color: color),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  final LectureLinkStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case LectureLinkStatus.pending:
        color = Colors.orange;
        label = 'قيد الانتظار';
        break;
      case LectureLinkStatus.approved:
        color = Colors.green;
        label = 'موافق';
        break;
      case LectureLinkStatus.broken:
        color = Colors.red;
        label = 'معطل';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
