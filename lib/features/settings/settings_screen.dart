import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_controller.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/app_utils.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (user != null) ...[
              _buildProfileSection(user),
              const SizedBox(height: 32),
            ],

            _buildSectionTitle('عام'),
            _buildSettingsTile(
              icon: Icons.notifications_outlined,
              title: 'الإشعارات',
              subtitle: 'تخصيص تنبيهات التطبيق',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.language,
              title: 'اللغة',
              subtitle: 'العربية (الافتراضي)',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.dark_mode_outlined,
              title: 'المظهر',
              subtitle: ref.watch(themeProvider) == ThemeMode.dark
                  ? 'داكن'
                  : 'فاتح',
              trailing: Switch(
                value: ref.watch(themeProvider) == ThemeMode.dark,
                onChanged: (v) =>
                    ref.read(themeProvider.notifier).toggleTheme(v),
              ),
              onTap: () => ref
                  .read(themeProvider.notifier)
                  .toggleTheme(ref.read(themeProvider) != ThemeMode.dark),
            ),

            const SizedBox(height: 24),
            _buildSectionTitle('الأمان والخصوصية'),
            _buildSettingsTile(
              icon: Icons.lock_outline,
              title: 'تغيير كلمة المرور',
              onTap: () => _showChangePasswordDialog(context, ref),
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'سياسة الخصوصية',
              onTap: () => _showPrivacyPolicy(context),
            ),

            const SizedBox(height: 24),
            _buildSectionTitle('عن التطبيق'),
            _buildSettingsTile(
              icon: Icons.info_outline,
              title: 'الإصدار',
              subtitle: '1.0.0',
              onTap: () {},
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(color: Colors.red),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  elevation: 0,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFF6366F1),
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  user.email,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF6366F1)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.black87, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 12))
            : null,
        trailing:
            trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    print('USER: Showing change password dialog');
    final user = ref.read(authControllerProvider).value;
    final controller = TextEditingController(text: user?.email ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = controller.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                AppUtils.showSnackBar(
                  context,
                  'يرجى إدخال بريد إلكتروني صحيح',
                  isError: true,
                );
                return;
              }

              try {
                await ref
                    .read(authControllerProvider.notifier)
                    .resetPassword(email);
                if (context.mounted) {
                  AppUtils.showSnackBar(
                    context,
                    'تم إرسال رابط إعادة التعيين بنجاح',
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  AppUtils.showSnackBar(
                    context,
                    'حدث خطأ أثناء الإرسال: $e',
                    isError: true,
                  );
                }
              }
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سياسة الخصوصية'),
        content: const SingleChildScrollView(
          child: Text(
            '1. البيانات التي نجمعها: نجمع البيانات اللازمة لتقديم الخدمات التعليمية والإدارية.\n'
            '2. استخدام البيانات: تستخدم البيانات لتحسين الأداء وتوثيق الأنشطة.\n'
            '3. مشاركة البيانات: لا نشارك بياناتك مع أطراف ثالثة دون إذنك.\n\n'
            'للمزيد من المعلومات يرجى التواصل مع الإدارة.\n\n',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}
