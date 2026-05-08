import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notification_model.dart';

class NotificationsService {
  static final FlutterLocalNotificationsPlugin
  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static Function(String? actionUrl)? onNotificationTapped;

  static Future<void> initialize({
    Function(String? actionUrl)? onTapped,
  }) async {
    onNotificationTapped = onTapped;
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
          onDidReceiveLocalNotification: (id, title, body, payload) async {
            // Handle notification received when app is in foreground on iOS
          },
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap with deep linking
        if (onNotificationTapped != null) {
          onNotificationTapped!(response.payload);
        }
      },
    );

    // Request permissions on Android 13+
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static Future<void> showNotification({
    required NotificationModel notification,
    required Function(String? payload)? onSelectNotification,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'coloc_app_channel',
          'Coloc App Notifications',
          channelDescription: 'Notifications for ColocApp',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          enableVibration: true,
          enableSound: true,
        );

    final DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
          badgeNumber: 1,
        );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      notification.id.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: notification.actionUrl,
    );
  }

  /// Show notification for new message
  static Future<void> showMessageNotification({
    required String senderName,
    required String messagePreview,
    required String? actionUrl,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Message de $senderName',
      body: messagePreview,
      type: NotificationType.message,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
    );

    await showNotification(notification: notification);
  }

  /// Show notification for new expense
  static Future<void> showExpenseNotification({
    required String expenseTitle,
    required String amount,
    required String paidBy,
    required String? actionUrl,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Nouvelle dépense',
      body: '$expenseTitle ($amount €) - Payée par $paidBy',
      type: NotificationType.expense,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
    );

    await showNotification(notification: notification);
  }

  /// Show notification for event reminder
  static Future<void> showEventReminderNotification({
    required String eventTitle,
    required String eventTime,
    required String? actionUrl,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Rappel événement',
      body: '$eventTitle à $eventTime',
      type: NotificationType.eventReminder,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
    );

    await showNotification(notification: notification);
  }

  /// Show notification for task assignment
  static Future<void> showTaskAssignedNotification({
    required String taskTitle,
    required String assignedBy,
    required String? actionUrl,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Nouvelle tâche assignée',
      body: '$taskTitle - Assignée par $assignedBy',
      type: NotificationType.taskAssigned,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
    );

    await showNotification(notification: notification);
  }

  static Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}
