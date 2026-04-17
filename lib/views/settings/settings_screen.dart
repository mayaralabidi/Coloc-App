import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import 'admin_screen.dart';
import 'members_screen.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAdmin;
    final hasColoc = auth.hasColoc;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Paramètres',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Compte ────────────────────────────────────────────────────
          _buildSectionHeader('Compte'),
          _buildListTile(
            context,
            Icons.person_outline,
            'Mon profil',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          _buildListTile(
            context,
            Icons.notifications_none,
            'Préférences de notification',
            onTap: () => _showComingSoon(context),
          ),

          const SizedBox(height: 24),

          // ── Colocation ──────────────────────────────────────────────
          _buildSectionHeader('Colocation'),
          _buildListTile(
            context,
            Icons.group_outlined,
            'Membres de la colocation',
            onTap: hasColoc
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MembersScreen()),
                    )
                : null,
          ),
          _buildListTile(
            context,
            Icons.home_outlined,
            'Détails de l\'appartement',
            onTap: () => _showApartmentDetails(context),
          ),

          // Admin-only tile
          if (isAdmin)
            _buildListTile(
              context,
              Icons.admin_panel_settings_outlined,
              'Administration',
              textColor: const Color(0xFF6366F1),
              iconColor: const Color(0xFF6366F1),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminScreen()),
              ),
            ),

          const SizedBox(height: 24),

          // ── Général ──────────────────────────────────────────────────
          _buildSectionHeader('Général'),
          _buildListTile(context, Icons.help_outline, 'Aide & Support',
              onTap: () => _showComingSoon(context)),
          _buildListTile(context, Icons.info_outline, 'À propos de Coloc\'App',
              onTap: () => _showAbout(context)),

          const SizedBox(height: 32),

          // Logout
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final colocProvider = context.read<ColocationProvider>();
              final navigator = Navigator.of(context);
              await auth.logout();
              colocProvider.clear();
              navigator.popUntil((route) => route.isFirst);
            },
            child: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8, top: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context,
    IconData icon,
    String title, {
    Color textColor = Colors.black87,
    Color iconColor = Colors.black54,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: onTap != null ? iconColor : Colors.grey.shade300),
        title: Text(
          title,
          style: TextStyle(
            color: onTap != null ? textColor : Colors.grey.shade400,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cette fonctionnalité arrivera bientôt !')),
    );
  }

  void _showApartmentDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails de l\'appartement'),
        content: const Text('Adresse: 42 Rue de la Coloc, Tunis\nSuperficie: 85m²\nLoyer: 1200 DT'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Coloc\'App',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.home_work_rounded, color: Color(0xFF6366F1), size: 40),
      children: [
        const Text('La meilleure application pour gérer votre colocation avec vos amis.'),
      ],
    );
  }
}
