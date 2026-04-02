import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: index.isEven ? const Color(0xFFF97316).withOpacity(0.1) : const Color(0xFF6366F1).withOpacity(0.1),
                child: Icon(index.isEven ? Icons.receipt_long : Icons.assignment_turned_in, color: index.isEven ? const Color(0xFFF97316) : const Color(0xFF6366F1)),
              ),
              title: const Text("Nouvelle dépense ajoutée", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text("Marie a ajouté « Courses Auchan »", style: TextStyle(fontSize: 13)),
              trailing: Text("Il y a 2h", style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
            ),
          );
        },
      ),
    );
  }
}
