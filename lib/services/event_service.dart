import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Stream of events for a colocation ─────────────────────────────────
  Stream<List<EventModel>> getEventsStream(String colocId) {
    return _db
        .collection('events')
        .where('colocId', isEqualTo: colocId)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  // ── Create a new event ────────────────────────────────────────────────
  Future<void> createEvent(EventModel event) async {
    await _db.collection('events').doc().set(event.toMap());
  }

  // ── Fetch upcoming events ───────────────────────────────────────────
  Future<List<EventModel>> fetchUpcomingEvents(String colocId) async {
    final now = DateTime.now();
    final query = await _db
        .collection('events')
        .where('colocId', isEqualTo: colocId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .orderBy('date', descending: false)
        .get();
    
    return query.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
  }

  // ── Delete an event ──────────────────────────────────────────────────
  Future<void> deleteEvent(String eventId) async {
    await _db.collection('events').doc(eventId).delete();
  }
}
