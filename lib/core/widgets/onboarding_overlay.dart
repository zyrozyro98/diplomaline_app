import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/enums.dart';

class OnboardingStep {
  final String title;
  final String description;
  final IconData icon;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class OnboardingOverlay extends StatefulWidget {
  final UserRole role;
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  const OnboardingOverlay({
    super.key,
    required this.role,
    required this.onComplete,
    required this.onSkip,
  });

  @override
  State<OnboardingOverlay> createState() => _OnboardingOverlayState();
}

class _OnboardingOverlayState extends State<OnboardingOverlay> {
  int _currentIndex = 0;

  List<OnboardingStep> _getSteps() {
    switch (widget.role) {
      case UserRole.admin:
        return [
          OnboardingStep(
            title: 'لوحة التحكم الشاملة',
            description:
                'أهلاً بك يا مدير! هنا يمكنك متابعة كل صغيرة وكبيرة في المؤسسة.',
            icon: Icons.dashboard_customize_rounded,
          ),
          OnboardingStep(
            title: 'إدارة الموظفين',
            description:
                'راقب حضور الموظفين وأداءهم، وقم بإدارة الصلاحيات بسهولة.',
            icon: Icons.people_alt_rounded,
          ),
          OnboardingStep(
            title: 'التقارير المالية',
            description: 'رسوم بيانية دقيقة توضح لك دخل المؤسسة ومصروفاتها.',
            icon: Icons.analytics_rounded,
          ),
        ];
      case UserRole.accountant:
        return [
          OnboardingStep(
            title: 'المركز المالي',
            description: 'واجهتك الأساسية لتسجيل المدفوعات ومتابعة الاشتراكات.',
            icon: Icons.account_balance_wallet_rounded,
          ),
          OnboardingStep(
            title: 'بحث سريع عن الطلاب',
            description:
                'ابحث عن أي طالب برقم هاتفه لتسجيل دفعة جديدة في ثوانٍ.',
            icon: Icons.person_search_rounded,
          ),
          OnboardingStep(
            title: 'إدارة السندات',
            description:
                'أصدر سندات القبض وتابع العمليات المالية الشهرية بدقة.',
            icon: Icons.receipt_long_rounded,
          ),
        ];
      case UserRole.homework:
        return [
          OnboardingStep(
            title: 'إدارة الواجبات والطلبات',
            description: 'استقبل طلبات الطلاب وقم بتنفيذها في الوقت المحدد.',
            icon: Icons.assignment_rounded,
          ),
          OnboardingStep(
            title: 'التواصل مع الطلاب',
            description: 'تواصل مباشرة مع الطلاب عبر واتساب لمناقشة المهام.',
            icon: Icons.chat_bubble_rounded,
          ),
        ];
      case UserRole.exam:
        return [
          OnboardingStep(
            title: 'مركز الاختبارات',
            description:
                'قم بإدارة القاعات وتوزيع الحلول ومتابعة الغياب في الاختبارات.',
            icon: Icons.security_rounded,
          ),
          OnboardingStep(
            title: 'الأمان والسرية',
            description:
                'نظام إدارة بيانات الدخول لضمان وصول الطلاب لاختباراتهم بأمان.',
            icon: Icons.vpn_key_rounded,
          ),
        ];
      case UserRole.preparation:
        return [
          OnboardingStep(
            title: 'نظام التحضير الذكي',
            description: 'قم بتحضير الطلاب يومياً ومتابعة الغياب والإنذارات.',
            icon: Icons.how_to_reg_rounded,
          ),
          OnboardingStep(
            title: 'بلاغات الغياب',
            description:
                'أرسل تنبيهات فورية للطلاب المتغيبين لحثهم على الانضباط.',
            icon: Icons.notification_important_rounded,
          ),
        ];
      case UserRole.dataManagement:
        return [
          OnboardingStep(
            title: 'مركز إدارة البيانات',
            description:
                'نقطة التحكم المركزية لبيانات الطلاب والتخصصات والجامعات.',
            icon: Icons.storage_rounded,
          ),
          OnboardingStep(
            title: 'تصحيح وتدقيق البيانات',
            description:
                'قم بمراجعة طلبات تصحيح البيانات وضمان جودة المعلومات المسجلة.',
            icon: Icons.fact_check_rounded,
          ),
        ];
      default:
        return [
          OnboardingStep(
            title: 'مرحباً بك',
            description: 'استكشف مهامك وابدأ عملك المبدع معنا اليوم.',
            icon: Icons.rocket_launch_rounded,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = _getSteps();
    final step = steps[_currentIndex];
    final isLast = _currentIndex == steps.length - 1;

    return Material(
      color: Colors.black.withValues(alpha: 0.85),
      child: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF4F46E5).withValues(alpha: 0.2),
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated Icon
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: Container(
                      key: ValueKey(_currentIndex),
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Icon(step.icon, size: 60.sp, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 40.h),

                  // Text Content
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      key: ValueKey(_currentIndex + 100),
                      children: [
                        Text(
                          step.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          step.description,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14.sp,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 60.h),

                  // Progress Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      steps.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        width: index == _currentIndex ? 24.w : 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          color: index == _currentIndex
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: widget.onSkip,
                          child: Text(
                            'تخطي للجولة',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isLast) {
                              widget.onComplete();
                            } else {
                              setState(() => _currentIndex++);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            isLast ? 'ابدأ الآن' : 'التالي',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
