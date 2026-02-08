import 'package:flutter/material.dart';

enum UserRole {
  admin,
  preparation,
  communication,
  homework,
  exam,
  dataManagement,
  accountant,
}

enum StudentStatus { active, graduated, suspended, withdrawn }

enum AttendanceStatus { present, absent, late }

enum TaskType { homework, quiz, exam, editStudent, deleteStudent }

enum TaskStatus { pending, inProgress, completed, problem }

enum TaskPriority { low, medium, high, urgent }

enum PaymentMethod { alRajhi, alinma, alJazira }

enum ProblemType {
  attendance,
  homework,
  quiz,
  exam,
  platform,
  payment,
  dataCorrection,
  withdrawnStudent,
  incorrectCredentials,
  lowAttendance,
  noAttendanceToday,
  missingGrade,
}

extension ProblemTypeExt on ProblemType {
  String get arabicName {
    switch (this) {
      case ProblemType.attendance:
        return 'لم يتم التحضير';
      case ProblemType.lowAttendance:
        return 'نسبة الحضور ناقصة';
      case ProblemType.noAttendanceToday:
        return 'ماعندهم حضور اليوم';
      case ProblemType.homework:
        return 'لم يتم حل الواجب';
      case ProblemType.quiz:
        return 'لم يتم حل الكويز';
      case ProblemType.exam:
        return 'لم يتم حل الاختبار';
      case ProblemType.platform:
        return 'مشكلة تقنية في المنصة';
      case ProblemType.payment:
        return 'بلاغ مالي';
      case ProblemType.dataCorrection:
        return 'تصحيح بيانات';
      case ProblemType.withdrawnStudent:
        return 'طالب منسحب';
      case ProblemType.incorrectCredentials:
        return 'بيانات خطأ';
      case ProblemType.missingGrade:
        return 'درجة ناقصة';
    }
  }
}

enum ProblemStatus { open, inProgress, resolved, closed, rejected, withdrawn }

extension ProblemStatusExt on ProblemStatus {
  String get arabicName {
    switch (this) {
      case ProblemStatus.open:
        return 'مفتوحة';
      case ProblemStatus.inProgress:
        return 'قيد المعالجة';
      case ProblemStatus.resolved:
        return 'محلولة';
      case ProblemStatus.closed:
        return 'مغلقة';
      case ProblemStatus.rejected:
        return 'مرفوضة';
      case ProblemStatus.withdrawn:
        return 'منسحب';
    }
  }

  Color get color {
    switch (this) {
      case ProblemStatus.open:
        return Colors.red;
      case ProblemStatus.inProgress:
        return Colors.orange;
      case ProblemStatus.resolved:
        return Colors.green;
      case ProblemStatus.closed:
        return Colors.grey;
      case ProblemStatus.rejected:
        return Colors.red.shade900;
      case ProblemStatus.withdrawn:
        return Colors.blueGrey;
    }
  }
}

enum ProblemPriority { low, medium, high }

extension ProblemPriorityExt on ProblemPriority {
  String get arabicName {
    switch (this) {
      case ProblemPriority.low:
        return 'منخفضة';
      case ProblemPriority.medium:
        return 'متوسطة';
      case ProblemPriority.high:
        return 'عاجلة';
    }
  }

  Color get color {
    switch (this) {
      case ProblemPriority.low:
        return Colors.blue;
      case ProblemPriority.medium:
        return Colors.orange;
      case ProblemPriority.high:
        return Colors.red;
    }
  }
}

enum NotificationType { task, payment, attendance, problem, system }

enum ReportType { daily, weekly, monthly, performance }

enum RequestType {
  leave,
  advancePayment,
  salaryIssue,
  technicalSupport,
  supplies,
  other,
}

enum RequestStatus { pending, approved, rejected, inProgress }

enum LectureLinkStatus { pending, approved, broken }
