import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notifications_service.dart';

class NotificationsProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;

  List<NotificationModel> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  int get unreadCount => unreadNotifications.length;

  /// Add a new notification and show it
  Future<void> addNotification({
    required NotificationModel notification,
  }) async {
    // Add to list (insert at beginning so newest is first)
    _notifications.insert(0, notification);
    notifyListeners();

    // Show the notification
    await NotificationsService.showNotification(notification: notification);

    // Keep only last 50 notifications to avoid memory issues
    if (_notifications.length > 50) {
      _notifications = _notifications.sublist(0, 50);
    }
  }

  /// Add message notification
  Future<void> addMessageNotification({
    required String senderName,
    required String messagePreview,
    required String? actionUrl,
    required String? messageId,
  }) async {
    final notification = NotificationModel(
      id: '${DateTime.now().millisecondsSinceEpoch}_msg',
      title: 'Message de $senderName',
      body: messagePreview.length > 100
          ? '${messagePreview.substring(0, 100)}...'
          : messagePreview,
      type: NotificationType.message,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
      relatedId: messageId,
    );

    await addNotification(notification: notification);
    await NotificationsService.showMessageNotification(
      senderName: senderName,
      messagePreview: messagePreview,
      actionUrl: actionUrl,
    );
  }

  /// Add expense notification
  Future<void> addExpenseNotification({
    required String expenseTitle,
    required String amount,
    required String paidBy,
    required String? actionUrl,
    required String? expenseId,
  }) async {
    final notification = NotificationModel(
      id: '${DateTime.now().millisecondsSinceEpoch}_exp',
      title: 'Nouvelle dépense',
      body: '$expenseTitle ($amount €) - Payée par $paidBy',
      type: NotificationType.expense,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
      relatedId: expenseId,
    );

    await addNotification(notification: notification);
    await NotificationsService.showExpenseNotification(
      expenseTitle: expenseTitle,
      amount: amount,
      paidBy: paidBy,
      actionUrl: actionUrl,
    );
  }

  /// Add event reminder notification
  Future<void> addEventReminderNotification({
    required String eventTitle,
    required String eventTime,
    required String? actionUrl,
    required String? eventId,
  }) async {
    final notification = NotificationModel(
      id: '${DateTime.now().millisecondsSinceEpoch}_evt',
      title: 'Rappel événement',
      body: '$eventTitle à $eventTime',
      type: NotificationType.eventReminder,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
      relatedId: eventId,
    );

    await addNotification(notification: notification);
    await NotificationsService.showEventReminderNotification(
      eventTitle: eventTitle,
      eventTime: eventTime,
      actionUrl: actionUrl,
    );
  }

  /// Add task assignment notification
  Future<void> addTaskAssignedNotification({
    required String taskTitle,
    required String assignedBy,
    required String? actionUrl,
    required String? taskId,
  }) async {
    final notification = NotificationModel(
      id: '${DateTime.now().millisecondsSinceEpoch}_task',
      title: 'Nouvelle tâche assignée',
      body: '$taskTitle - Assignée par $assignedBy',
      type: NotificationType.taskAssigned,
      timestamp: DateTime.now(),
      actionUrl: actionUrl,
      relatedId: taskId,
    );

    await addNotification(notification: notification);
    await NotificationsService.showTaskAssignedNotification(
      taskTitle: taskTitle,
      assignedBy: assignedBy,
      actionUrl: actionUrl,
    );
  }

  /// Mark notification as read
  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  /// Delete notification
  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    notifyListeners();
  }

  /// Clear all notifications
  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  /// Get notifications by type
  List<NotificationModel> getNotificationsByType(NotificationType type) {
    return _notifications.where((n) => n.type == type).toList();
  }
}
