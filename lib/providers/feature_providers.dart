import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/students/student_repository.dart';
import '../features/attendance/attendance_repository.dart';
import '../features/tasks/task_repository.dart';
import '../features/payments/payment_repository.dart';

import '../features/staff/staff_repository.dart';
import '../features/chat/chat_repository.dart';
import '../features/staff/log_repository.dart';
import '../features/staff/request_repository.dart';
import '../features/staff/problem_repository.dart';
import '../features/staff/staff_attendance_repository.dart';
import '../features/lectures/lecture_link_repository.dart';
import '../models/staff_request_model.dart';

import 'auth_controller.dart';
import '../core/constants/enums.dart';
import '../features/notifications/notification_repository.dart';
import '../models/notification_model.dart';
import '../features/settings/settings_repository.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import '../models/task_model.dart';
import '../models/problem_model.dart';
import '../models/log_model.dart';
import '../models/attendance_model.dart';
import '../models/payment_model.dart';
import '../models/message_model.dart';

final studentRepositoryProvider = Provider((ref) => StudentRepository());
final attendanceRepositoryProvider = Provider((ref) => AttendanceRepository());
final taskRepositoryProvider = Provider((ref) => TaskRepository());
final paymentRepositoryProvider = Provider((ref) => PaymentRepository());
final staffRepositoryProvider = Provider((ref) => StaffRepository());
final chatRepositoryProvider = Provider((ref) => ChatRepository());
final logRepositoryProvider = Provider((ref) => LogRepository());
final problemRepositoryProvider = Provider((ref) => ProblemRepository());
final staffAttendanceRepositoryProvider = Provider(
  (ref) => StaffAttendanceRepository(),
);
final lectureLinkRepositoryProvider = Provider(
  (ref) => LectureLinkRepository(),
);

// Stream Providers for real-time data
final staffListProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<UserModel>[]);
  return ref.watch(staffRepositoryProvider).getAllStaff();
});

final staffPerformanceProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<String, int>{});
  return ref.watch(staffRepositoryProvider).getStaffPerformance();
});

final recentLogsProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<LogModel>[]);
  return ref.watch(logRepositoryProvider).getRecentLogs();
});

final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((
  ref,
  channelId,
) {
  return ref.watch(chatRepositoryProvider).getMessages(channelId);
});

final activeChatChannelsProvider = StreamProvider((ref) {
  return ref.watch(chatRepositoryProvider).getActiveChannels();
});

final studentsListProvider = StreamProvider.family<List<StudentModel>, String>((
  ref,
  query,
) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<StudentModel>[]);

  final stream = ref.watch(studentRepositoryProvider).searchStudents(query);

  if (auth.role != UserRole.admin && auth.role != UserRole.dataManagement) {
    return stream.map(
      (students) =>
          students.where((s) => s.status != StudentStatus.withdrawn).toList(),
    );
  }

  return stream;
});

final studentAttendanceProvider = StreamProvider.family((
  ref,
  String studentId,
) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<AttendanceModel>[]);
  return ref
      .watch(attendanceRepositoryProvider)
      .getStudentAttendance(studentId);
});

final studentPaymentsProvider = StreamProvider.family((ref, String studentId) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<PaymentModel>[]);
  return ref.watch(paymentRepositoryProvider).getStudentPayments(studentId);
});

final dailyAttendanceProvider = StreamProvider.family((ref, DateTime date) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<AttendanceModel>[]);
  return ref.watch(attendanceRepositoryProvider).getDailyAttendance(date);
});

final tasksByTypeProvider = StreamProvider.family((
  ref,
  Map<String, String> params,
) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<TaskModel>[]);

  final type = TaskType.values.byName(params['type']!);
  final statusString = params['status'];
  final status = statusString != null
      ? TaskStatus.values.byName(statusString)
      : null;

  return ref.watch(taskRepositoryProvider).getTasksByType(type, status: status);
});

final tasksProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<TaskModel>[]);
  return ref.watch(taskRepositoryProvider).getAllTasks();
});

final totalRevenueProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(0.0);
  return ref.watch(studentRepositoryProvider).getTotalBalance();
});

final activeTasksCountProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(0);
  return ref.watch(taskRepositoryProvider).getActiveTasksCount();
});

final revenueByUniversityProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<String, double>{});
  return ref.watch(studentRepositoryProvider).getRevenueByUniversity();
});

final recentProblemsProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<ProblemModel>[]);
  return ref.watch(problemRepositoryProvider).getRecentProblems();
});

final studentTasksProvider = StreamProvider.family((ref, String studentId) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<TaskModel>[]);
  return ref.watch(taskRepositoryProvider).getTasksByStudent(studentId);
});

final studentProblemsProvider = StreamProvider.family((ref, String studentId) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<ProblemModel>[]);
  return ref.watch(problemRepositoryProvider).getProblemsByStudent(studentId);
});

// Requests
final requestRepositoryProvider = Provider((ref) => RequestRepository());

final myRequestsProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream<List<StaffRequestModel>>.empty();
  return ref.watch(requestRepositoryProvider).getMyRequests(user.id);
});

final allRequestsProvider = StreamProvider((ref) {
  final auth = ref.watch(authControllerProvider).value;
  if (auth == null) return Stream.value(<StaffRequestModel>[]);
  return ref.watch(requestRepositoryProvider).getAllRequests();
});

// Notifications
final notificationRepositoryProvider = Provider(
  (ref) => NotificationRepository(),
);

final myNotificationsProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream<List<NotificationModel>>.empty();
  return ref.watch(notificationRepositoryProvider).getMyNotifications(user.id);
});

// Settings
final settingsRepositoryProvider = Provider((ref) => SettingsRepository());

final universitiesProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream<List<String>>.empty();
  return ref.watch(settingsRepositoryProvider).getUniversities();
});

final specializationsProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream<List<String>>.empty();
  return ref.watch(settingsRepositoryProvider).getSpecializations();
});

final batchesProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return const Stream<List<String>>.empty();
  return ref.watch(settingsRepositoryProvider).getBatches();
});

// Staff Attendance
final todayStaffAttendanceProvider = StreamProvider((ref) {
  final user = ref.watch(authControllerProvider).value;
  if (user == null) return Stream.value(null);
  return ref
      .watch(staffAttendanceRepositoryProvider)
      .watchTodayAttendance(user.id);
});

final workingHoursProvider = StreamProvider((ref) {
  return ref.watch(staffAttendanceRepositoryProvider).watchWorkingHours();
});

final staffDailyAttendanceProvider = StreamProvider.family((
  ref,
  DateTime date,
) {
  return ref.watch(staffAttendanceRepositoryProvider).getDailyAttendance(date);
});

final staffLeaderboardProvider = StreamProvider((ref) {
  return ref.watch(staffAttendanceRepositoryProvider).getStaffLeaderboard();
});

// Single student by ID
final studentByIdProvider = StreamProvider.family((ref, String studentId) {
  return ref.watch(studentRepositoryProvider).getStudentById(studentId);
});

// Lecture Links
final pendingLectureLinksProvider = StreamProvider((ref) {
  return ref.watch(lectureLinkRepositoryProvider).getPendingLinks();
});

final allLectureLinksProvider = StreamProvider((ref) {
  return ref.watch(lectureLinkRepositoryProvider).getAllLinks();
});

final monthlyPaymentsProvider = StreamProvider((ref) {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  return ref
      .watch(paymentRepositoryProvider)
      .watchPaymentsRange(startOfMonth, endOfMonth);
});

final problemPermissionsProvider = StreamProvider((ref) {
  return ref.watch(settingsRepositoryProvider).getProblemPermissions();
});
