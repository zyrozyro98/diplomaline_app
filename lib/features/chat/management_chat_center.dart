import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/feature_providers.dart';
import '../../models/user_model.dart';
import 'staff_chat_screen.dart';

class ManagementChatCenter extends ConsumerWidget {
  const ManagementChatCenter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We want a list of all staff members to open chats with them
    final staffAsync = ref.watch(staffListProvider);
    final activeChannelsAsync = ref.watch(activeChatChannelsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'مركز إدارة التواصل',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: staffAsync.when(
        data: (staffList) {
          return activeChannelsAsync.when(
            data: (activeIds) {
              // Separate staff into those with active chats and those without
              final activeStaff = staffList
                  .where((s) => activeIds.contains(s.id))
                  .toList();
              final otherStaff = staffList
                  .where((s) => !activeIds.contains(s.id))
                  .toList();

              if (staffList.isEmpty) {
                return const Center(
                  child: Text('لا يوجد موظفين مسجلين حالياً'),
                );
              }

              return ListView(
                padding: EdgeInsets.all(20.w),
                children: [
                  if (activeStaff.isNotEmpty) ...[
                    _sectionHeader('محادثات نشطة'),
                    ...activeStaff.map((s) => _staffChatTile(context, s, true)),
                    SizedBox(height: 24.h),
                  ],
                  _sectionHeader('بقية الفريق'),
                  ...otherStaff.map((s) => _staffChatTile(context, s, false)),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('خطأ في تحميل القنوات: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطأ في تحميل الموظفين: $e')),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w900,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _staffChatTile(BuildContext context, UserModel user, bool isActive) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) =>
                  StaffChatScreen(channelId: user.id, channelName: user.name),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: isActive
              ? Colors.indigo.shade50
              : Colors.grey.shade100,
          child: Text(
            user.name[0],
            style: TextStyle(
              color: isActive ? Colors.indigo : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          user.role.name,
          style: TextStyle(fontSize: 11.sp, color: Colors.blueGrey),
        ),
        trailing: isActive
            ? const Icon(
                Icons.mark_chat_unread_rounded,
                color: Colors.indigo,
                size: 20,
              )
            : const Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.grey,
                size: 20,
              ),
      ),
    );
  }
}
