import 'package:flutter/material.dart';
import '../../widgets/gradient_button.dart';

class JoinColocScreen extends StatelessWidget {
  const JoinColocScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text("Rejoindre", style: TextStyle(color: Colors.black87)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Code d'invitation", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text("Entrez le code à 6 caractères fourni par vos colocataires.", style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 32),
            TextField(
              decoration: InputDecoration(
                hintText: "EX: AB12CD",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.vpn_key_outlined),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const Spacer(),
            GradientButton(
              text: "Rejoindre la colocation",
              onPressed: () {
                // Navigate to dashboard
              },
            ),
          ],
        ),
      ),
    );
  }
}
