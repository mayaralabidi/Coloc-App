import 'dart:async';
import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/messages_service.dart';
import '../services/file_service.dart';
import 'dart:io';

class MessagesProvider with ChangeNotifier {
  final MessagesService _service = MessagesService();
  List<MessageModel> _messages = [];
  StreamSubscription? _sub;
  bool _isLoading = false;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;

  void init(String colocId, {String? currentUserId, String? currentUserName}) {
    _sub?.cancel();
    _isLoading = true;
    notifyListeners();

    _sub = _service
        .getMessagesStream(colocId)
        .listen(
          (data) async {
            _messages = data;
            _isLoading = false;
            notifyListeners();

            // Seed a welcome message if there are no messages yet
            if (_messages.isEmpty &&
                currentUserId != null &&
                currentUserName != null) {
              try {
                await sendMessage(
                  colocId: colocId,
                  senderId: currentUserId,
                  senderName: currentUserName,
                  text: 'Bienvenue dans la conversation de la colocation !',
                );
              } catch (_) {
                // ignore
              }
            }
          },
          onError: (err) {
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> sendMessage({
    required String colocId,
    required String senderId,
    required String senderName,
    required String text,
    File? attachment,
  }) async {
    String? attachmentUrl;
    String? attachmentStoragePath;
    String? attachmentName;
    if (attachment != null) {
      final result = await FileService().uploadAttachment(
        file: attachment,
        colocId: colocId,
      );
      attachmentUrl = result['downloadUrl'];
      attachmentStoragePath = result['storagePath'];
      attachmentName = result['fileName'];
    }

    final msg = MessageModel(
      id: '',
      senderId: senderId,
      senderName: senderName,
      text: text,
      timestamp: DateTime.now(),
      readBy: [],
      attachmentUrl: attachmentUrl,
      attachmentStoragePath: attachmentStoragePath,
      attachmentName: attachmentName,
    );
    await _service.sendMessage(colocId, msg);
  }

  Future<void> markRead(String colocId, String messageId, String userId) async {
    await _service.markMessageRead(colocId, messageId, userId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
