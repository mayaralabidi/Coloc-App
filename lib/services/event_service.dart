import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _eventCollection(String colocId) {
    return _db.collection('colocations').doc(colocId).collection('events');
  }

  // ── Stream of events for a colocation ─────────────────────────────────
  Stream<List<EventModel>> getEventsStream(String colocId) {
    return _eventCollection(colocId)
        .orderBy('date', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => EventModel.fromFirestore(doc)).toList(),
        );
  }

  // ── Create a new event ────────────────────────────────────────────────
  /// Creates a new event in Firestore and returns the generated document id.
  Future<String> createEvent(EventModel event) async {
    final docRef = _eventCollection(event.colocId).doc();
    await docRef.set(event.toMap());
    return docRef.id;
  }

  /// Update an existing event by id with new values from [event].
  Future<void> updateEvent(String eventId, EventModel event) async {
    await _eventCollection(event.colocId).doc(eventId).update(event.toMap());
  }

  // ── Fetch upcoming events ───────────────────────────────────────────
  Future<List<EventModel>> fetchUpcomingEvents(String colocId) async {
    final now = DateTime.now();
    final query = await _eventCollection(colocId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .orderBy('date', descending: false)
        .get();

    return query.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
  }

  // ── Delete an event ──────────────────────────────────────────────────
  Future<void> deleteEvent(String colocId, String eventId) async {
    await _eventCollection(colocId).doc(eventId).delete();
  }
}
