import 'dart:async';
import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/event_notifications_service.dart';

class EventsProvider with ChangeNotifier {
  final EventService _eventService = EventService();
  List<EventModel> _events = [];
  bool _isLoading = false;
  StreamSubscription? _eventsSub;

  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;

  // ── Initialization ──────────────────────────────────────────────────────
  void init(String? colocId) {
    if (colocId == null || colocId.isEmpty) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _eventsSub?.cancel();
    _isLoading = true;
    notifyListeners();

    _eventsSub = _eventService
        .getEventsStream(colocId)
        .listen(
          (data) {
            _events = data;
            _isLoading = false;
            notifyListeners();
          },
          onError: (err) {
            _isLoading = false;
            notifyListeners();
            debugPrint('Error in events stream: $err');
          },
        );
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    super.dispose();
  }

  // ── Actions ─────────────────────────────────────────────────────────────
  Future<void> addEvent(EventModel event) async {
    // Optimistic add locally with a placeholder id until Firestore returns the real id
    final placeholder = event.copyWith(
      id: 'pending_${DateTime.now().millisecondsSinceEpoch}',
    );
    _events.add(placeholder);
    notifyListeners();

    try {
      final createdId = await _eventService.createEvent(event);
      // Replace placeholder with real event fetched from Firestore stream
      // but also update local list quickly for immediate UI feedback
      final index = _events.indexWhere((e) => e.id == placeholder.id);
      if (index != -1) {
        _events[index] = event.copyWith(id: createdId);
      } else {
        _events.add(event.copyWith(id: createdId));
      }
      notifyListeners();

      // If the event is a reminder, schedule a local reminder (stub)
      if (event.isReminder) {
        _scheduleReminder(event.copyWith(id: createdId));
      }
    } catch (e) {
      debugPrint('Failed to create event: $e');
      // rollback optimistic update
      _events.removeWhere((e) => e.id == placeholder.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateEvent(EventModel event) async {
    try {
      await _eventService.updateEvent(event.id, event);
      final index = _events.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        _events[index] = event;
        notifyListeners();
      }
      if (event.isReminder) {
        _scheduleReminder(event);
      }
    } catch (e) {
      debugPrint('Failed to update event: $e');
      rethrow;
    }
  }

  Future<void> deleteEvent(String colocId, String eventId) async {
    // Cancel scheduled reminders before deleting the event
    await EventNotificationsService.cancelEventReminders(eventId);
    await _eventService.deleteEvent(colocId, eventId);
  }

  // ── Getters ────────────────────────────────────────────────────────────
  List<EventModel> get todayEvents {
    final today = DateTime.now();
    return _events.where((event) {
      return event.date.year == today.year &&
          event.date.month == today.month &&
          event.date.day == today.day;
    }).toList();
  }

  // ── Reminder scheduling ───────────────────────────────────────────────
  void _scheduleReminder(EventModel event) {
    // Schedule event reminders (30 min before and 1 day before)
    EventNotificationsService.scheduleEventReminders(event)
        .then((_) {
          debugPrint(
            'Event reminders scheduled for ${event.title} on ${event.date.toIso8601String()}',
          );
        })
        .catchError((e) {
          debugPrint('Failed to schedule event reminders: $e');
        });
  }
}
