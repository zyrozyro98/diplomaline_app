import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';

class UniversityManagementScreen extends ConsumerStatefulWidget {
  const UniversityManagementScreen({super.key});

  @override
  ConsumerState<UniversityManagementScreen> createState() =>
      _UniversityManagementScreenState();
}

class _UniversityManagementScreenState
    extends ConsumerState<UniversityManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _addTextController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _url = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _addTextController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addItem(bool isUniversity) async {
    final text = _addTextController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى إدخال الاسم')));
      return;
    }

    try {
      if (isUniversity) {
        await ref
            .read(settingsRepositoryProvider)
            .addUniversity(text, url: _url);
      } else {
        await ref.read(settingsRepositoryProvider).addSpecialization(text);
      }
      _addTextController.clear();
      _url = '';
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تمت الإضافة بنجاح ✨')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  void _showAddDialog(BuildContext context, bool isUniversity) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isUniversity ? 'إضافة جامعة جديدة' : 'إضافة تخصص جديد',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 20.h),
                TextField(
                  controller: _addTextController,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      isUniversity
                          ? Icons.school_rounded
                          : Icons.category_rounded,
                      color: const Color(0xFF6366F1),
                    ),
                    hintText: isUniversity
                        ? 'اسم الجامعة التعليمية'
                        : 'اسم التخصص الأكاديمي',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (isUniversity) ...[
                  SizedBox(height: 16.h),
                  TextField(
                    onChanged: (v) => _url = v,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.link_rounded,
                        color: Color(0xFF6366F1),
                      ),
                      hintText: 'رابط المنصة التعليمية (اختياري)',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _addItem(isUniversity),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: const Text(
                          'حفظ الإضافة',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 180.h,
              pinned: true,
              stretch: true,
              backgroundColor: const Color(0xFF0F172A),
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF6366F1), Color(0xFF1E293B)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: -50,
                      bottom: -50,
                      child: Icon(
                        Icons.settings_suggest_rounded,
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
                            'إعدادات النظام الذكية',
                            style: TextStyle(
                              color: Colors.blueAccent.shade100,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'إدارة الجامعات والتخصصات',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن جامعة أو تخصص مضاف...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF6366F1),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                Container(
                  color: const Color(0xFFF1F5F9),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF6366F1),
                    unselectedLabelColor: const Color(0xFF64748B),
                    indicatorColor: const Color(0xFF6366F1),
                    indicatorWeight: 4,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14.sp,
                    ),
                    tabs: const [
                      Tab(text: 'الجامعات'),
                      Tab(text: 'التخصصات'),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [_buildList(true), _buildList(false)],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _addTextController.clear();
          _showAddDialog(context, _tabController.index == 0);
        },
        backgroundColor: const Color(0xFF6366F1),
        label: const Text(
          'إضافة جديد',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildList(bool isUniversity) {
    final provider = isUniversity
        ? universitiesProvider
        : specializationsProvider;
    final asyncList = ref.watch(provider);

    return asyncList.when(
      data: (list) {
        final filteredList = list
            .where(
              (item) => item.toLowerCase().contains(_searchQuery.toLowerCase()),
            )
            .toList();
        if (filteredList.isEmpty) {
          return _buildEmptyState();
        }
        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          itemCount: filteredList.length,
          itemBuilder: (context, index) {
            final item = filteredList[index];
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.black.withValues(alpha: 0.02)),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                leading: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    isUniversity
                        ? Icons.account_balance_rounded
                        : Icons.history_edu_rounded,
                    color: const Color(0xFF6366F1),
                    size: 20.sp,
                  ),
                ),
                title: Text(
                  item,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
                subtitle: isUniversity
                    ? StreamBuilder<String?>(
                        stream: Stream.fromFuture(
                          ref
                              .read(settingsRepositoryProvider)
                              .getUniversityUrl(item),
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data != null) {
                            return Text(
                              snapshot.data!,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.blue,
                              ),
                            );
                          }
                          return Text(
                            'لا يوجد رابط منصة',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : null,
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _confirmDelete(item, isUniversity),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خطأ في التحميل: $e')),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 60.sp,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 12.h),
          Text(
            'لا توجد نتائج مطابقة',
            style: TextStyle(color: Colors.grey, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(String item, bool isUniversity) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف "$item" نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text(
              'حذف الآن',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (isUniversity) {
        await ref.read(settingsRepositoryProvider).removeUniversity(item);
      } else {
        await ref.read(settingsRepositoryProvider).removeSpecialization(item);
      }
    }
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SliverAppBarDelegate(this.child);
  @override
  Widget build(context, shrinkOffset, overlapsContent) => child;
  @override
  double get maxExtent => 60.0;
  @override
  double get minExtent => 60.0;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
