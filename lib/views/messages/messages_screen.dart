import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/messages_controller.dart';
import '../../controllers/auth_controller.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _controller = TextEditingController();
  File? _pendingAttachment;
  String? _pendingAttachmentName;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.pickFiles();
    if (result == null) return;
    final file = result.files.single;
    if (file.path == null) return;
    setState(() {
      _pendingAttachment = File(file.path!);
      _pendingAttachmentName = file.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final messagesProv = context.watch<MessagesProvider>();
    final colocId = auth.currentUser?.colocId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: const Color(0xFF8B5CF6),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesProv.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: messagesProv.messages.length,
                    itemBuilder: (context, idx) {
                      final msg = messagesProv.messages[idx];
                      final isMe = msg.senderId == auth.currentUser?.id;
                      final hasAttachment =
                          (msg.attachmentUrl ?? '').isNotEmpty;

                      // mark as read if it's not mine and I haven't read it yet
                      if (!isMe &&
                          auth.currentUser != null &&
                          !msg.readBy.contains(auth.currentUser!.id)) {
                        // fire-and-forget
                        messagesProv.markRead(
                          colocId ?? '',
                          msg.id,
                          auth.currentUser!.id,
                        );
                      }

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? const Color(0xFFF97316)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isMe)
                                Text(
                                  msg.senderName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              if (msg.text.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    color: isMe ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                              if (hasAttachment) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final uri = Uri.tryParse(
                                      msg.attachmentUrl!,
                                    );
                                    if (uri != null &&
                                        await canLaunchUrl(uri)) {
                                      await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.attach_file,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        msg.attachmentName ?? 'Pièce jointe',
                                        style: TextStyle(
                                          color: isMe
                                              ? Colors.white
                                              : Colors.blue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatTime(msg.timestamp),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isMe && msg.readBy.isNotEmpty)
                                    Text(
                                      msg.readBy.length == 1
                                          ? 'Vu'
                                          : 'Vu par ${msg.readBy.length}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isMe
                                            ? Colors.white70
                                            : Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          if (_pendingAttachmentName != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.attach_file),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_pendingAttachmentName!)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _pendingAttachment = null;
                      _pendingAttachmentName = null;
                    }),
                  ),
                ],
              ),
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _pickAttachment,
                    icon: const Icon(Icons.attach_file),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Écrire un message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                    ),
                    onPressed: () async {
                      final text = _controller.text.trim();
                      if ((text.isEmpty && _pendingAttachment == null) ||
                          colocId == null) {
                        return;
                      }
                      await messagesProv.sendMessage(
                        colocId: colocId,
                        senderId: auth.currentUser!.id,
                        senderName: auth.currentUser!.name,
                        text: text,
                        attachment: _pendingAttachment,
                      );
                      _controller.clear();
                      setState(() {
                        _pendingAttachment = null;
                        _pendingAttachmentName = null;
                      });

                      // scroll to bottom
                      await Future.delayed(const Duration(milliseconds: 200));
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    },
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
