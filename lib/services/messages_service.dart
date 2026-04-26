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

  Future<bool> sendMessage(String colocId, MessageModel message) async {
    final col = _messagesCol(colocId);
    try {
      await col.add(message.toMap());
      return true;
    } catch (_) {
      return false;
    }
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

  Future<bool> editMessage(
    String colocId,
    String messageId,
    String newText,
  ) async {
    final docRef = _messagesCol(colocId).doc(messageId);
    try {
      await docRef.update({'text': newText, 'editedAt': Timestamp.now()});
      return true;
    } catch (_) {
      return false;
    }
  }
}
