import 'dart:async';
import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';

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

    _eventsSub = _eventService.getEventsStream(colocId).listen((data) {
      _events = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error in events stream: $err');
    });
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    super.dispose();
  }

  // ── Actions ─────────────────────────────────────────────────────────────
  Future<void> addEvent(EventModel event) async {
    await _eventService.createEvent(event);
  }

  Future<void> deleteEvent(String eventId) async {
    await _eventService.deleteEvent(eventId);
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
}
