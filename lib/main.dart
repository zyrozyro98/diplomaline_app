import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'package:diplomaline/features/attendance/preparation_dashboard.dart';
import 'package:diplomaline/features/staff/admin_dashboard.dart';
import 'package:diplomaline/features/staff/communication_dashboard.dart';
import 'package:diplomaline/features/tasks/exam_dashboard.dart';
import 'package:diplomaline/features/tasks/homework_dashboard.dart';
import 'package:diplomaline/features/data_management/data_management_dashboard.dart';
import 'package:diplomaline/features/staff/accountant_dashboard.dart';
import 'package:diplomaline/providers/auth_controller.dart';
import 'package:diplomaline/features/staff/attendance_service.dart';
import 'core/widgets/restart_widget.dart';

import 'core/constants/enums.dart';

import 'package:diplomaline/features/auth/login_screen.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'features/notifications/notification_service.dart';
import 'core/theme/theme_provider.dart';

import 'dart:developer' as dev;

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('ar', null);

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Enable offline persistence
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } catch (e) {
      // Ignore if already initialized or settings locked
    }

    try {
      await Supabase.initialize(
        url: 'https://mhewqxzplptthqdkhlfm.supabase.co',
        anonKey: 'sb_publishable_yP5r781L3ApZ8mIiyvrX9Q_K79SYjxH',
      );
    } catch (e) {
      dev.log('Supabase initialization failed: $e');
      // Continue even if Supabase fails, as some features might still work
    }

    try {
      await NotificationService.initialize();
    } catch (e) {
      dev.log('Notification initialization failed: $e');
    }

    runApp(
      RestartWidget(
        key: restartAppKey,
        child: const ProviderScope(child: MyApp()),
      ),
    );
  } catch (e, stack) {
    dev.log('Critical initialization error', error: e, stackTrace: stack);
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'وقع خطأ أثناء تشغيل التطبيق. يرجى التحقق من اتصال الإنترنت.\n\nError: $e',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeProvider);

    // Initialize automatic attendance service
    ref.watch(attendanceServiceProvider);

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          key: ValueKey(authState.valueOrNull?.id ?? 'logged-out'),
          title: 'دبلومالاين',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          locale: const Locale('ar', 'SA'),
          supportedLocales: const [Locale('ar', 'SA')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },
          home: authState.when(
            data: (user) {
              if (user == null) {
                return const LoginScreen();
              }

              dev.log(
                'NAVIGATING: User role is ${user.role} (Status: ${user.status})',
              );

              // Navigate based on role
              switch (user.role) {
                case UserRole.admin:
                  return const AdminDashboard();
                case UserRole.preparation:
                  return const PreparationDashboard();
                case UserRole.communication:
                  return const CommunicationDashboard();
                case UserRole.homework:
                  return const HomeworkDashboard();
                case UserRole.exam:
                  return const ExamDashboard();
                case UserRole.dataManagement:
                  return const DataManagementDashboard();
                case UserRole.accountant:
                  return const AccountantDashboard();
              }
            },
            loading: () => Scaffold(
              backgroundColor: const Color(0xFF0F172A),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/logo.jpg', width: 100.w),
                    SizedBox(height: 24.h),
                    const CircularProgressIndicator(color: Color(0xFFF59E0B)),
                  ],
                ),
              ),
            ),
            error: (e, stack) => Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 64,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'حدث خطأ في جلب بيانات المستخدم:\n$e',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      SizedBox(height: 24.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () =>
                                ref.refresh(authControllerProvider),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueGrey,
                            ),
                            child: const Text('تحديث التطبيق'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(authControllerProvider.notifier)
                                .signOut(),
                            child: const Text('تسجيل الخروج'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
