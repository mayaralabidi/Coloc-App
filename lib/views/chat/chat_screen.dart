import 'package:flutter/material.dart';
import '../messages/messages_screen.dart' as live_messages;

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const live_messages.MessagesScreen();
  }
}
