import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final String colocId;
  final String createdById;

  EventModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    this.location = '',
    required this.colocId,
    required this.createdById,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'location': location,
      'colocId': colocId,
      'createdById': createdById,
    };
  }

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      location: data['location'] ?? '',
      colocId: data['colocId'] ?? '',
      createdById: data['createdById'] ?? '',
    );
  }
}
