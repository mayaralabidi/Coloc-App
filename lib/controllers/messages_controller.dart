import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../services/messages_service.dart';
import '../services/file_service.dart';
import 'notifications_controller.dart';
import 'dart:io';

class MessagesProvider with ChangeNotifier {
  final MessagesService _service = MessagesService();
  List<MessageModel> _messages = [];
  StreamSubscription? _sub;
  bool _isLoading = false;
  String? _lastAttachmentError;
  String? _lastSendError;
  int _previousMessageCount = 0;
  String? _currentUserId;
  NotificationsProvider? _notificationsProvider;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get lastAttachmentError => _lastAttachmentError;
  String? get lastSendError => _lastSendError;

  void setNotificationsProvider(NotificationsProvider provider) {
    _notificationsProvider = provider;
  }

  void init(String colocId, {String? currentUserId, String? currentUserName}) {
    _currentUserId = currentUserId;
    _sub?.cancel();
    _isLoading = true;
    notifyListeners();

    _sub = _service
        .getMessagesStream(colocId)
        .listen(
          (data) async {
            // Check for new messages and notify
            if (_messages.isNotEmpty &&
                data.length > _previousMessageCount &&
                _notificationsProvider != null &&
                currentUserId != null) {
              // Get the new messages
              final newMessages = data.sublist(_previousMessageCount);
              for (final msg in newMessages.reversed) {
                // Only notify if message is from someone else
                if (msg.senderId != currentUserId) {
                  await _notificationsProvider!.addMessageNotification(
                    senderName: msg.senderName,
                    messagePreview: msg.text.isNotEmpty
                        ? msg.text
                        : '📎 Pièce jointe',
                    actionUrl: '/messages',
                    messageId: msg.id,
                  );
                }
              }
            }

            _previousMessageCount = data.length;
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

  Future<bool> sendMessage({
    required String colocId,
    required String senderId,
    required String senderName,
    required String text,
    File? attachment,
  }) async {
    _lastAttachmentError = null;
    _lastSendError = null;
    String? attachmentUrl;
    String? attachmentStoragePath;
    String? attachmentName;
    if (attachment != null) {
      try {
        final result = await FileService().uploadAttachment(
          file: attachment,
          colocId: colocId,
        );
        attachmentUrl = result['downloadUrl'];
        attachmentStoragePath = result['storagePath'];
        attachmentName = result['fileName'];
      } catch (e) {
        _lastAttachmentError =
            'La pièce jointe n\'a pas pu être envoyée. Le message a été transmis sans fichier.';
      }
    }

    final msg = MessageModel(
      id: '',
      colocId: colocId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      timestamp: DateTime.now(),
      readBy: [],
      attachmentUrl: attachmentUrl,
      attachmentStoragePath: attachmentStoragePath,
      attachmentName: attachmentName,
    );
    try {
      final sent = await _service.sendMessage(colocId, msg);
      if (!sent) {
        _lastSendError =
            'Vous n\'avez pas l\'autorisation d\'envoyer des messages dans cette colocation.';
        return false;
      }
      return _lastAttachmentError == null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        _lastSendError =
            'Vous n\'avez pas l\'autorisation d\'envoyer des messages dans cette colocation.';
      } else {
        _lastSendError = 'Impossible d\'envoyer le message pour le moment.';
      }
      return false;
    } catch (_) {
      _lastSendError = 'Impossible d\'envoyer le message pour le moment.';
      return false;
    }
  }

  Future<void> markRead(String colocId, String messageId, String userId) async {
    await _service.markMessageRead(colocId, messageId, userId);
  }

  Future<bool> editMessage(
    String colocId,
    String messageId,
    String newText,
  ) async {
    _lastSendError = null;
    try {
      final success = await _service.editMessage(colocId, messageId, newText);
      if (!success) {
        _lastSendError = 'Erreur lors de la modification du message.';
      }
      return success;
    } catch (e) {
      _lastSendError = 'Impossible de modifier le message.';
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
