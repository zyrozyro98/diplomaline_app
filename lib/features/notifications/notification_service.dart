import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: 'task_channel',
        channelName: 'Tasks Notifications',
        channelDescription: 'Notifications for new tasks and assignments',
        defaultColor: const Color(0xFF6366F1),
        ledColor: Colors.white,
        importance: NotificationImportance.High,
      ),
      NotificationChannel(
        channelKey: 'attendance_channel',
        channelName: 'Attendance Alerts',
        channelDescription: 'Alerts for student attendance status',
        defaultColor: const Color(0xFFF59E0B),
        ledColor: Colors.white,
        importance: NotificationImportance.High,
        playSound: true,
      ),
      NotificationChannel(
        channelKey: 'problem_channel',
        channelName: 'Problem Reports',
        channelDescription: 'Notifications for new reported problems',
        defaultColor: const Color(0xFFEF4444),
        ledColor: Colors.white,
        importance: NotificationImportance.High,
        playSound: true,
      ),
      NotificationChannel(
        channelKey: 'payment_channel',
        channelName: 'Financial Updates',
        channelDescription: 'Notifications about payments and salaries',
        defaultColor: const Color(0xFF10B981),
        ledColor: Colors.green,
        importance: NotificationImportance.High,
      ),
      NotificationChannel(
        channelKey: 'system_channel',
        channelName: 'System Announcements',
        channelDescription: 'General system notifications',
        defaultColor: const Color(0xFF64748B),
        ledColor: Colors.blue,
        importance: NotificationImportance.Default,
      ),
    ], debug: true);

    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    required String channelKey,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: channelKey,
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        payload: payload,
      ),
    );
  }

  // Helpers
  static Future<void> showTaskNotification({
    required int id,
    required String title,
    required String body,
  }) => showNotification(
    id: id,
    title: title,
    body: body,
    channelKey: 'task_channel',
  );

  static Future<void> showAttendanceNotification({
    required int id,
    required String title,
    required String body,
  }) => showNotification(
    id: id,
    title: title,
    body: body,
    channelKey: 'attendance_channel',
  );

  static Future<void> showProblemNotification({
    required int id,
    required String title,
    required String body,
  }) => showNotification(
    id: id,
    title: title,
    body: body,
    channelKey: 'problem_channel',
  );

  static Future<void> showPaymentNotification({
    required int id,
    required String title,
    required String body,
  }) => showNotification(
    id: id,
    title: title,
    body: body,
    channelKey: 'payment_channel',
  );
}
