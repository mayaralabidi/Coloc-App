import 'package:flutter/material.dart';
import '../models/event_model.dart';
import 'notifications_service.dart';

class EventNotificationsService {
  /// Schedule reminders for an event (30 min and 1 day before)
  static Future<void> scheduleEventReminders(EventModel event) async {
    try {
      // Schedule reminder 30 minutes before
      await NotificationsService.scheduleEventReminder(
        eventId: '${event.id}_30min',
        eventTitle: event.title,
        eventDateTime: event.date,
        minutesBefore: 30,
      );

      // Schedule reminder 1 day before
      await NotificationsService.scheduleEventReminder(
        eventId: '${event.id}_1day',
        eventTitle: event.title,
        eventDateTime: event.date,
        minutesBefore: 1440, // 24 hours
      );

      debugPrint('Event reminders scheduled for: ${event.title}');
    } catch (e) {
      debugPrint('Error scheduling event reminders: $e');
    }
  }

  /// Cancel all reminders for an event
  static Future<void> cancelEventReminders(String eventId) async {
    try {
      await NotificationsService.cancelEventReminder('${eventId}_30min');
      await NotificationsService.cancelEventReminder('${eventId}_1day');
      debugPrint('Event reminders cancelled for: $eventId');
    } catch (e) {
      debugPrint('Error cancelling event reminders: $e');
    }
  }
}
