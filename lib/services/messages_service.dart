import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class MessagesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _messagesCol(String colocId) {
    return _db.collection('colocations').doc(colocId).collection('messages');
  }

  Stream<List<MessageModel>> getMessagesStream(String colocId) {
    return _messagesCol(colocId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => MessageModel.fromFirestore(d)).toList(),
        );
  }

  Future<void> sendMessage(String colocId, MessageModel message) async {
    final col = _messagesCol(colocId);
    await col.add(message.toMap());
  }

  Future<void> markMessageRead(
    String colocId,
    String messageId,
    String userId,
  ) async {
    final docRef = _messagesCol(colocId).doc(messageId);
    await docRef.update({
      'readBy': FieldValue.arrayUnion([userId]),
    });
  }
}
