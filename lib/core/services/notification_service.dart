import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../../data/models/task_model.dart' hide Priority;
import '../../data/repositories/task_repository.dart';
import '../../data/models/task_activity_model.dart';

/// Provider for notification service
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});

/// Callback for handling notification taps (defined at top level for isolate access)
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  // Handle background notification tap - this will be handled by the app when it opens
}

/// Service for managing local notifications
class NotificationService {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'task_reminders';
  static const String _channelName = 'Task Reminders';
  static const String _channelDescription =
      'Notifications for task reminders and due dates';

  /// Callback when notification is tapped
  void Function(String taskId)? onNotificationTap;

  NotificationService(this._ref);

  /// Initialize the notification service
  Future<void> init() async {
    // Skip initialization on web - notifications not supported
    if (kIsWeb) return;

    // Initialize timezone
    tz_data.initializeTimeZones();

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Linux initialization settings
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
      linux: linuxSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Create notification channel for Android
    if (!kIsWeb && Platform.isAndroid) {
      await _createAndroidChannel();
    }
  }

  /// Create Android notification channel
  Future<void> _createAndroidChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    final taskId = response.payload;
    if (taskId != null && onNotificationTap != null) {
      onNotificationTap!(taskId);
    }
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;

    if (Platform.isIOS || Platform.isMacOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }

    if (Platform.isAndroid) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      return result ?? false;
    }

    return true;
  }

  /// Schedule a notification for a task
  Future<void> scheduleTaskNotification(Task task) async {
    if (kIsWeb) return;
    if (!task.notification.enabled) return;

    DateTime? notifyTime;

    // Determine notification time
    if (task.notification.snoozedUntil != null &&
        task.notification.snoozedUntil!.isAfter(DateTime.now())) {
      notifyTime = task.notification.snoozedUntil;
    } else if (task.notification.reminderTime != null) {
      notifyTime = task.notification.reminderTime;
    } else if (task.dueDate != null &&
        task.notification.reminderMinutesBefore != null) {
      notifyTime = task.dueDate!.subtract(
        Duration(minutes: task.notification.reminderMinutesBefore!),
      );
    }

    if (notifyTime == null || notifyTime.isBefore(DateTime.now())) return;

    // Create notification details
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    // Schedule the notification
    await _notifications.zonedSchedule(
      task.id.hashCode,
      task.title,
      task.description ?? _getNotificationBody(task),
      tz.TZDateTime.from(notifyTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // uiLocalNotificationDateInterpretation:
      //     UILocalNotificationDateInterpretation.absoluteTime,
      payload: task.id,
    );
  }

  /// Get notification body text
  String _getNotificationBody(Task task) {
    if (task.dueDate != null) {
      return 'Due: ${_formatDateTime(task.dueDate!)}';
    }
    return 'Reminder for your task';
  }

  /// Format date time for notification
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// Cancel notification for a task
  Future<void> cancelTaskNotification(String taskId) async {
    if (kIsWeb) return;
    await _notifications.cancel(taskId.hashCode);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _notifications.cancelAll();
  }

  /// Snooze a task notification
  Future<Task> snoozeNotification(String taskId, Duration snoozeFor) async {
    final taskRepo = _ref.read(taskRepositoryProvider);
    final task = taskRepo.getTaskById(taskId);
    if (task == null) throw Exception('Task not found');

    // Cancel current notification
    await cancelTaskNotification(taskId);

    // Update task with new snooze time
    final snoozedUntil = DateTime.now().add(snoozeFor);
    final updatedTask = await taskRepo.updateTaskNotification(
      taskId,
      task.notification.copyWith(
        snoozedUntil: snoozedUntil,
        snoozeCount: task.notification.snoozeCount + 1,
      ),
    );

    // Log snooze activity
    await taskRepo.logActivity(
      taskId,
      task.title,
      ActivityType.reminderSnoozed,
      'Snoozed for ${snoozeFor.inMinutes} minutes',
    );

    // Schedule new notification
    await scheduleTaskNotification(updatedTask);

    return updatedTask;
  }

  /// Reschedule all notifications (e.g., after app restart)
  Future<void> rescheduleAllNotifications() async {
    if (kIsWeb) return;

    final taskRepo = _ref.read(taskRepositoryProvider);
    final tasks = taskRepo.getAllTasks();

    for (final task in tasks) {
      if (!task.isCompleted && task.notification.enabled) {
        await scheduleTaskNotification(task);
      }
    }
  }

  /// Show immediate notification (for testing)
  Future<void> showImmediateNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }
}
