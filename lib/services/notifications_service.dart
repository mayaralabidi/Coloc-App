import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_model.dart';

class NotificationsService {
  static final FlutterLocalNotificationsPlugin
  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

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

    // Setup Firebase Cloud Messaging for push notifications
    await _setupFCM();
  }

  static Future<void> _setupFCM() async {
    final fcm = FirebaseMessaging.instance;

    // Request notification permissions on iOS
    await fcm.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Get FCM token for device
    final token = await fcm.getToken();
    debugPrint('FCM Token: $token');
    await _saveFcmToken(token);

    fcm.onTokenRefresh.listen((newToken) async {
      debugPrint('FCM Token refreshed: $newToken');
      await _saveFcmToken(newToken);
    });

    // Handle notification when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        'Message received in foreground: ${message.notification?.title}',
      );
      _handleRemoteMessage(message);
    });

    // Handle notification when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
        'App opened from notification: ${message.notification?.title}',
      );
      if (onNotificationTapped != null && message.data['actionUrl'] != null) {
        onNotificationTapped!(message.data['actionUrl']);
      }
    });

    // Handle when app is completely closed
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  static Future<void> _saveFcmToken(String? token) async {
    final user = _auth.currentUser;
    if (user == null || token == null || token.isEmpty) {
      return;
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('FCM token stored for user ${user.uid}');
    } catch (e) {
      debugPrint('Failed to store FCM token: $e');
    }
  }

  static Future<void> _handleRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      await showNotification(
        notification: NotificationModel(
          id:
              message.messageId ??
              'fcm_${DateTime.now().millisecondsSinceEpoch}',
          title: notification.title ?? 'Notification',
          body: notification.body ?? '',
          type: _getNotificationTypeFromData(data),
          timestamp: DateTime.now(),
          actionUrl: data['actionUrl'],
          data: data,
        ),
      );
    }
  }

  static NotificationType _getNotificationTypeFromData(
    Map<String, dynamic> data,
  ) {
    final type = data['type'] ?? 'message';
    switch (type) {
      case 'expense':
        return NotificationType.expense;
      case 'eventReminder':
        return NotificationType.eventReminder;
      case 'taskAssigned':
        return NotificationType.taskAssigned;
      case 'documentShared':
        return NotificationType.documentShared;
      case 'expenseApproved':
        return NotificationType.expenseApproved;
      default:
        return NotificationType.message;
    }
  }

  // Background message handler - must be top-level function
  static Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    debugPrint('Handling background message: ${message.notification?.title}');
    await _handleRemoteMessage(message);
  }

  static Future<void> showNotification({
    required NotificationModel notification,
    Function(String? payload)? onSelectNotification,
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

  /// Schedule a notification for a specific time (used for event reminders)
  static Future<void> scheduleEventReminder({
    required String eventId,
    required String eventTitle,
    required DateTime eventDateTime,
    required int minutesBefore,
  }) async {
    try {
      final scheduledTime = eventDateTime.subtract(
        Duration(minutes: minutesBefore),
      );

      // Don't schedule if the time has already passed
      if (scheduledTime.isBefore(DateTime.now())) {
        return;
      }

      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      const AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
            'event_reminders_channel',
            'Event Reminders',
            channelDescription: 'Reminders for upcoming events',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
          );

      final DarwinNotificationDetails iosNotificationDetails =
          DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            presentBadge: true,
          );

      final NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: iosNotificationDetails,
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        eventId.hashCode,
        'Rappel: $eventTitle',
        'L\'événement commence dans $minutesBefore minutes',
        tzScheduledTime,
        notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/calendar',
      );

      debugPrint(
        'Event reminder scheduled for $eventTitle at ${tzScheduledTime.toString()}',
      );
    } catch (e) {
      debugPrint('Error scheduling event reminder: $e');
    }
  }

  /// Cancel scheduled event reminder
  static Future<void> cancelEventReminder(String eventId) async {
    await _flutterLocalNotificationsPlugin.cancel(eventId.hashCode);
  }
}
