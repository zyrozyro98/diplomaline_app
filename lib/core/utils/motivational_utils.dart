import 'dart:math';
import '../../core/utils/app_utils.dart';
import '../../core/constants/enums.dart';

class MotivationalUtils {
  static String getGreeting(String name) {
    final hour = AppUtils.saudiNow.hour;
    final firstName = name.split(' ').first;

    if (hour >= 5 && hour < 12) {
      return 'صباح الخير والإنتاجية، $firstName ☀️';
    } else if (hour >= 12 && hour < 17) {
      return 'طاب يومك بكل خير، $firstName ✨';
    } else if (hour >= 17 && hour < 20) {
      return 'مساء الخير والهمة، $firstName 🌙';
    } else {
      return 'ليلة هادئة ومبدعة، $firstName 💫';
    }
  }

  static String getMotivationalMessage(UserRole role) {
    final hour = AppUtils.saudiNow.hour;

    // Time-based context
    String timeContext = '';
    if (hour >= 8 && hour < 10) {
      timeContext = 'بداية يوم موفقة! ';
    } else if (hour >= 14 && hour < 16) {
      timeContext = 'شارفت المهام على الانتهاء، استمر! ';
    }

    final messages = {
      UserRole.admin: [
        'قيادة حكيمة تصنع فارقاً عظيماً اليوم.',
        'رؤيتك هي المحرك الأساسي لنجاح الفريق.',
        'إدارة ذكية ومستقبل مشرق ينتظرنا.',
      ],
      UserRole.communication: [
        'كلماتك الطيبة هي جسر التواصل مع طلابنا.',
        'سرعة استجابتك تعكس احترافية دبلومالاين.',
        'أنت واجهة النجاح في عيون الطلاب، استمر في العطاء.',
      ],
      UserRole.homework: [
        'دقتك في تصحيح الواجبات تبني عقولاً مبدعة.',
        'مساعدة الطلاب على الفهم هي أعظم رسالة.',
        'كل ملاحظة منك تقرب طالباً خطوة نحو حلمه.',
      ],
      UserRole.exam: [
        'نزاهة الاختبارات أمانة وأنت خير من يحملها.',
        'انضباطك هو سر جودة مخرجاتنا التعليمية.',
        'الهدوء والتركيز هما شعارك اليوم في إدارة القاعة.',
      ],
      UserRole.preparation: [
        'انضباط التحضير هو الخطوة الأولى لنجاح المحاضرة.',
        'متابعتك الدقيقة تضمن رحلة تعليمية منتظمة.',
        'وجودك الفعال يمنح الطلاب شعوراً بالاهتمام.',
      ],
      UserRole.accountant: [
        'دقتك المالية هي الركيزة الأساسية لاستقرارنا.',
        'الأرقام تحت إشرافك تعني الثقة والشفافية.',
        'تنظيمك المالي يسهم في تطوير خدماتنا بشكل أفضل.',
      ],
    };

    final roleMessages = messages[role] ?? ['بالتوفيق في مهامك اليوم! ✨'];
    final random = Random();
    return timeContext + roleMessages[random.nextInt(roleMessages.length)];
  }

  static String getSmartNudge({
    int? openProblems,
    int? pendingTasks,
    int? unrecordedAttendance,
    double? totalRevenue,
  }) {
    if (openProblems != null && openProblems > 5) {
      return '🚨 هناك $openProblems بلاغات معلقة؛ التدخل السريع يرفع رضا الطلاب.';
    }
    if (pendingTasks != null && pendingTasks > 10) {
      return '📥 لديك $pendingTasks مهام قيد الانتظار؛ التركيز الآن يوفر راحة المساء.';
    }
    if (unrecordedAttendance != null && unrecordedAttendance > 0) {
      return '📝 تذكير: هناك $unrecordedAttendance طلاب لم يتم تحضيرهم بعد.';
    }
    if (totalRevenue != null && totalRevenue > 0) {
      return '💰 الأداء المالي ممتاز اليوم! استمر في التميز.';
    }

    final nudges = [
      'تذكر أن نجاح الطالب هو نجاحنا جميعاً. 🎓',
      'الدقة في البيانات توفر الكثير من الوقت لاحقاً. ⚙️',
      'روح الفريق الواحد هي سر تميز دبلومالاين. 🤝',
      'هل شربت الماء اليوم؟ صحتك تهمنا أيضاً! 💧',
      'التواصل الفعال يحل نصف المشكلات قبل وقوعها. 💬',
    ];
    return nudges[Random().nextInt(nudges.length)];
  }
}
