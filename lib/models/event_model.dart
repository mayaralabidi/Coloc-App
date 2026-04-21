import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final bool isReminder;
  final List<String> participants;
  final DateTime date;
  final String location;
  final String colocId;
  final String createdById;

  EventModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isReminder = false,
    this.participants = const [],
    required this.date,
    this.location = '',
    required this.colocId,
    required this.createdById,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isReminder': isReminder,
      'participants': participants,
      'date': Timestamp.fromDate(date),
      'location': location,
      'colocId': colocId,
      'createdById': createdById,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isReminder,
    List<String>? participants,
    DateTime? date,
    String? location,
    String? colocId,
    String? createdById,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isReminder: isReminder ?? this.isReminder,
      participants: participants ?? this.participants,
      date: date ?? this.date,
      location: location ?? this.location,
      colocId: colocId ?? this.colocId,
      createdById: createdById ?? this.createdById,
    );
  }

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isReminder: data['isReminder'] ?? false,
      participants: data['participants'] == null
          ? []
          : List<String>.from(data['participants'] as List<dynamic>),
      date: (data['date'] as Timestamp).toDate(),
      location: data['location'] ?? '',
      colocId: data['colocId'] ?? '',
      createdById: data['createdById'] ?? '',
    );
  }
}
