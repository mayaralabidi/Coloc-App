import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/messages_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';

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
  bool _isSending = false;
  String? _initializedForColocId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.watch<AuthProvider>();
    final colocId = auth.currentUser?.colocId;

    if (colocId != null && colocId != _initializedForColocId) {
      _initializedForColocId = colocId;
      context.read<MessagesProvider>().init(
        colocId,
        currentUserId: auth.currentUser?.id,
        currentUserName: auth.currentUser?.name,
      );
    }
  }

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
    final colocProvider = context.watch<ColocationProvider>();
    final colocId = auth.currentUser?.colocId;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Avatar icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.home,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Colocation info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          colocProvider.currentColoc?.name ?? 'Messages',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${colocProvider.members.length} membres • 2 en ligne',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFD7C3FF),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Action buttons
                  IconButton(
                    icon: const Icon(
                      Icons.call_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.videocam_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'info',
                        child: Row(
                          children: [
                            Icon(Icons.info_outline),
                            SizedBox(width: 8),
                            Text('Infos coloc'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'settings',
                        child: Row(
                          children: [
                            Icon(Icons.settings_outlined),
                            SizedBox(width: 8),
                            Text('Paramètres'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey.shade50, Colors.grey.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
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
                        if (colocId != null &&
                            !isMe &&
                            auth.currentUser != null &&
                            !msg.readBy.contains(auth.currentUser!.id)) {
                          // fire-and-forget
                          messagesProv.markRead(
                            colocId,
                            msg.id,
                            auth.currentUser!.id,
                          );
                        }

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: GestureDetector(
                            onLongPress: isMe
                                ? () {
                                    _showEditDialog(
                                      context,
                                      msg,
                                      colocId!,
                                      messagesProv,
                                    );
                                  }
                                : null,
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
                                        color: isMe
                                            ? Colors.white
                                            : Colors.black87,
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
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        }
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.attach_file,
                                            size: 16,
                                            color: Colors.black54,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            msg.attachmentName ??
                                                'Pièce jointe',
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
                                      if (msg.editedAt != null) ...[
                                        const SizedBox(width: 4),
                                        Text(
                                          'Modifié',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontStyle: FontStyle.italic,
                                            color: isMe
                                                ? Colors.white60
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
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
                          ),
                        );
                      },
                    ),
            ),

            if (_pendingAttachmentName != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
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
                        if (_isSending) return;
                        final text = _controller.text.trim();
                        final scaffoldMessenger = ScaffoldMessenger.of(context);
                        if ((text.isEmpty && _pendingAttachment == null) ||
                            colocId == null ||
                            auth.currentUser == null) {
                          return;
                        }
                        setState(() {
                          _isSending = true;
                        });

                        try {
                          final attachmentUploaded = await messagesProv
                              .sendMessage(
                                colocId: colocId,
                                senderId: auth.currentUser!.id,
                                senderName: auth.currentUser!.name,
                                text: text,
                                attachment: _pendingAttachment,
                              );

                          if (!attachmentUploaded &&
                              messagesProv.lastSendError != null) {
                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text(messagesProv.lastSendError!),
                              ),
                            );
                            return;
                          }

                          _controller.clear();
                          if (mounted) {
                            setState(() {
                              _pendingAttachment = null;
                              _pendingAttachmentName = null;
                            });
                          }

                          if (mounted && !attachmentUploaded) {
                            final warning = messagesProv.lastAttachmentError;
                            if (warning != null) {
                              scaffoldMessenger.showSnackBar(
                                SnackBar(content: Text(warning)),
                              );
                            }
                          }

                          // scroll to bottom
                          await Future.delayed(
                            const Duration(milliseconds: 200),
                          );
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              _scrollController.position.maxScrollExtent,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        } catch (e) {
                          scaffoldMessenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                messagesProv.lastSendError ??
                                    'Impossible d\'envoyer le message.',
                              ),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() {
                              _isSending = false;
                            });
                          }
                        }
                      },
                      child: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    dynamic msg,
    String colocId,
    MessagesProvider messagesProv,
  ) {
    final editController = TextEditingController(text: msg.text);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le message'),
        content: TextField(
          controller: editController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Modifier votre message...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
            ),
            onPressed: () async {
              final newText = editController.text.trim();
              if (newText.isEmpty) {
                Navigator.pop(context);
                return;
              }

              final success = await messagesProv.editMessage(
                colocId,
                msg.id,
                newText,
              );

              if (mounted) {
                Navigator.pop(context);
                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        messagesProv.lastSendError ??
                            'Erreur lors de la modification',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Modifier'),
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
