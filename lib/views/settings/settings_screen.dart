import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Paramètres", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader("Compte"),
          _buildListTile(Icons.person_outline, "Mon profil"),
          _buildListTile(Icons.notifications_none, "Préférences de notification"),
          const SizedBox(height: 24),
          _buildSectionHeader("Colocation"),
          _buildListTile(Icons.group_outlined, "Membres de la colocation"),
          _buildListTile(Icons.home_outlined, "Détails de l'appartement"),
          _buildListTile(Icons.admin_panel_settings_outlined, "Administration", textColor: const Color(0xFF6366F1), iconColor: const Color(0xFF6366F1)),
          const SizedBox(height: 24),
          _buildSectionHeader("Général"),
          _buildListTile(Icons.help_outline, "Aide & Support"),
          _buildListTile(Icons.info_outline, "À propos de Coloc'App"),
          const SizedBox(height: 32),
          TextButton(
            onPressed: () {},
            child: const Text("Déconnexion", style: TextStyle(color: Colors.red, fontSize: 16)),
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
        style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, {Color textColor = Colors.black87, Color iconColor = Colors.black54}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {},
      ),
    );
  }
}
