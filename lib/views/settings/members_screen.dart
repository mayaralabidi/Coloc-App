import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../models/user_model.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final colocId = context.read<AuthProvider>().colocId;
      if (colocId != null) {
        context.read<ColocationProvider>().loadColocation(colocId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final coloc = context.watch<ColocationProvider>();
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.currentUser?.id;
    final isAdmin = auth.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Membres (${coloc.members.length})',
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: coloc.isLoading && coloc.members.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: coloc.members.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final member = coloc.members[i];
                return _MemberCard(
                  member: member,
                  isCurrentUser: member.id == currentUserId,
                  canRemove: isAdmin &&
                      member.id != currentUserId &&
                      member.role != 'admin',
                  onRemove: () async {
                    final provider = context.read<ColocationProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await provider.removeMember(member.id);
                    if (mounted && !ok) {
                      messenger.showSnackBar(
                        const SnackBar(
                            content: Text('Impossible de retirer ce membre')),
                      );
                    }
                  },
                );
              },
            ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final UserModel member;
  final bool isCurrentUser;
  final bool canRemove;
  final VoidCallback onRemove;

  const _MemberCard({
    required this.member,
    required this.isCurrentUser,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = member.role == 'admin';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: member.avatarUrl != null
              ? NetworkImage(member.avatarUrl!)
              : null,
          backgroundColor:
              const Color(0xFF6366F1).withValues(alpha: 0.1),
          child: member.avatarUrl == null
              ? Text(
                  member.name.isNotEmpty
                      ? member.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Color(0xFF6366F1),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                )
              : null,
        ),
        title: Text(
          member.name + (isCurrentUser ? ' (vous)' : ''),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          member.email,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isAdmin
                    ? const Color(0xFF6366F1).withValues(alpha: 0.1)
                    : const Color(0xFFF97316).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isAdmin ? 'Admin' : 'Membre',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isAdmin
                      ? const Color(0xFF6366F1)
                      : const Color(0xFFF97316),
                ),
              ),
            ),
            if (canRemove) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.person_remove_outlined,
                    color: Colors.red, size: 20),
                tooltip: 'Retirer',
                onPressed: onRemove,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
