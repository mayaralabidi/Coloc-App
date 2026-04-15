import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../models/user_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  @override
  void initState() {
    super.initState();
    // Load colocation data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final colocId = context.read<AuthProvider>().colocId;
      if (colocId != null) {
        context.read<ColocationProvider>().loadColocation(colocId);
      }
    });
  }

  Future<void> _regenerateCode() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Régénérer le code ?'),
        content: const Text(
          'L\'ancien code ne fonctionnera plus. Les membres déjà dans la colocation ne seront pas affectés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Régénérer'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ColocationProvider>().regenerateInviteCode();
    }
  }

  Future<void> _removeMember(UserModel member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Retirer ce membre ?'),
        content: Text(
          '${member.name} sera retiré(e) de la colocation. Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ColocationProvider>().removeMember(member.id);
    }
  }

  Future<void> _toggleRole(UserModel member) async {
    final newRole = member.role == 'admin' ? 'member' : 'admin';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(newRole == 'admin' ? 'Promouvoir ?' : 'Rendre membre ?'),
        content: Text(
          'Voulez-vous que ${member.name} devienne ${newRole == 'admin' ? 'administrateur' : 'membre'} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(newRole == 'admin' ? 'Promouvoir' : 'Changer'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ColocationProvider>().updateMemberRole(member.id, newRole);
    }
  }

  @override
  Widget build(BuildContext context) {
    final coloc = context.watch<ColocationProvider>();
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.currentUser?.id;
    final isLoading = coloc.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Administration',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: isLoading && coloc.currentColoc == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ── Invite Code Card ────────────────────────────────────
                _sectionHeader('Code d\'invitation', Icons.vpn_key_outlined, const Color(0xFF6366F1)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Partagez ce code avec vos colocataires',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            coloc.inviteCode ?? '------',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 8,
                            ),
                          ),
                          const Spacer(),
                          _iconButton(
                            icon: Icons.copy_outlined,
                            tooltip: 'Copier',
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: coloc.inviteCode ?? ''),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Code copié !'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _iconButton(
                            icon: Icons.refresh_outlined,
                            tooltip: 'Régénérer',
                            onPressed: _regenerateCode,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Members List ────────────────────────────────────────
                _sectionHeader(
                  'Membres (${coloc.members.length})',
                  Icons.group_outlined,
                  const Color(0xFFF97316),
                ),
                const SizedBox(height: 12),
                if (coloc.members.isEmpty)
                  _emptyState('Aucun membre pour l\'instant')
                else
                  ...coloc.members.map((member) {
                    final isCurrentUser = member.id == currentUserId;
                    final isAdmin = member.role == 'admin';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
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
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundImage: member.avatarUrl != null
                              ? NetworkImage(member.avatarUrl!)
                              : null,
                          backgroundColor: const Color(0xFF6366F1)
                              .withValues(alpha: 0.1),
                          child: member.avatarUrl == null
                              ? Text(
                                  member.name.isNotEmpty
                                      ? member.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: Color(0xFF6366F1),
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        title: Text(
                          member.name +
                              (isCurrentUser ? ' (vous)' : ''),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Text(
                          member.email,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _roleBadge(isAdmin),
                            if (!isCurrentUser) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                icon: Icon(
                                  isAdmin
                                      ? Icons.keyboard_arrow_down
                                      : Icons.keyboard_arrow_up,
                                  color: isAdmin
                                      ? const Color(0xFFF97316)
                                      : const Color(0xFF6366F1),
                                  size: 20,
                                ),
                                tooltip: isAdmin ? 'Rendre membre' : 'Rendre admin',
                                onPressed: () => _toggleRole(member),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.person_remove_outlined,
                                    color: Colors.red, size: 20),
                                tooltip: 'Retirer',
                                onPressed: () => _removeMember(member),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _roleBadge(bool isAdmin) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          color: isAdmin ? const Color(0xFF6366F1) : const Color(0xFFF97316),
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(message,
            style: TextStyle(color: Colors.grey.shade500)),
      ),
    );
  }
}
