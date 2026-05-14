import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/notifications_controller.dart';
import '../services/notifications_service.dart';
import '../models/notification_model.dart';

class DebugNotificationsPanel extends StatefulWidget {
  const DebugNotificationsPanel({super.key});

  @override
  State<DebugNotificationsPanel> createState() =>
      _DebugNotificationsPanelState();
}

class _DebugNotificationsPanelState extends State<DebugNotificationsPanel> {
  String? _fcmToken;

  @override
  void initState() {
    super.initState();
    _loadFcmToken();
  }

  Future<void> _loadFcmToken() async {
    // Note: Token should be printed during app init, but we can access it here if needed
    setState(() {
      _fcmToken = 'Check console for FCM Token';
    });
  }

  Future<void> _sendTestNotification(NotificationType type) async {
    final notificationsProvider = context.read<NotificationsProvider>();

    switch (type) {
      case NotificationType.message:
        await NotificationsService.showMessageNotification(
          senderName: 'Test User',
          messagePreview: 'This is a test message notification 💬',
          actionUrl: '/messages',
        );
        notificationsProvider.addMessageNotification(
          messageId: 'test_msg_${DateTime.now().millisecondsSinceEpoch}',
          senderName: 'Test User',
          messagePreview: 'This is a test message notification 💬',
          actionUrl: '/messages',
        );
        break;
      case NotificationType.expense:
        await NotificationsService.showExpenseNotification(
          expenseTitle: 'Dinner',
          amount: '25.50',
          paidBy: 'Test User',
          actionUrl: '/expenses',
        );
        notificationsProvider.addExpenseNotification(
          expenseId: 'test_exp_${DateTime.now().millisecondsSinceEpoch}',
          expenseTitle: 'Dinner',
          amount: '25.50',
          paidBy: 'Test User',
          actionUrl: '/expenses',
        );
        break;
      case NotificationType.eventReminder:
        await NotificationsService.showEventReminderNotification(
          eventTitle: 'Team Meeting',
          eventTime: '14:00',
          actionUrl: '/calendar',
        );
        notificationsProvider.addEventReminderNotification(
          eventId: 'test_evt_${DateTime.now().millisecondsSinceEpoch}',
          eventTitle: 'Team Meeting',
          eventTime: '14:00',
          actionUrl: '/calendar',
        );
        break;
      case NotificationType.taskAssigned:
        await NotificationsService.showTaskAssignedNotification(
          taskTitle: 'Review docs',
          assignedBy: 'Manager',
          actionUrl: '/tasks',
        );
        notificationsProvider.addTaskAssignedNotification(
          taskId: 'test_task_${DateTime.now().millisecondsSinceEpoch}',
          taskTitle: 'Review docs',
          assignedBy: 'Manager',
          actionUrl: '/tasks',
        );
        break;
      case NotificationType.documentShared:
      case NotificationType.expenseApproved:
        // Placeholder
        break;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${type.name} notification sent ✓'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🔧 Debug: Send Test Notifications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FCM Token:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _fcmToken ?? 'Loading...',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification(NotificationType.message),
              icon: const Icon(Icons.chat_bubble),
              label: const Text('💬 Message Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _sendTestNotification(NotificationType.expense),
              icon: const Icon(Icons.attach_money),
              label: const Text('💰 Expense Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () =>
                  _sendTestNotification(NotificationType.eventReminder),
              icon: const Icon(Icons.event),
              label: const Text('📅 Event Reminder Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () =>
                  _sendTestNotification(NotificationType.taskAssigned),
              icon: const Icon(Icons.assignment),
              label: const Text('✓ Task Assigned Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tap any button above to send a test notification to your app. Check the notifications screen to see them.',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
