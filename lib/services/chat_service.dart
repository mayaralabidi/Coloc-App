import '../models/message_model.dart';

class ChatService {
  Future<List<MessageModel>> fetchMessages(String chatId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      MessageModel(
        id: "m1",
        text: "Salut tout le monde !",
        senderId: "u2",
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      MessageModel(
        id: "m2",
        text: "Hey, n'oubliez pas les courses demain",
        senderId: "u1",
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  Future<void> sendMessage(String text, String senderId) async {
    // Mock save message
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
