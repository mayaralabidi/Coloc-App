import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final List<String> readBy;
  final String? attachmentUrl;
  final String? attachmentStoragePath;
  final String? attachmentName;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.readBy = const [],
    this.attachmentUrl,
    this.attachmentStoragePath,
    this.attachmentName,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'readBy': readBy,
      'attachmentUrl': attachmentUrl,
      'attachmentStoragePath': attachmentStoragePath,
      'attachmentName': attachmentName,
    };
  }

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final ts = data['timestamp'];
    DateTime time = DateTime.now();
    if (ts is Timestamp) time = ts.toDate();
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      text: data['text'] ?? '',
      timestamp: time,
      readBy: List<String>.from(data['readBy'] ?? []),
      attachmentUrl: data['attachmentUrl'],
      attachmentStoragePath: data['attachmentStoragePath'],
      attachmentName: data['attachmentName'],
    );
  }
}
