import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/document_controller.dart';
import '../../models/document_model.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => DocumentsScreenState();
}

class DocumentsScreenState extends State<DocumentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser?.colocId != null) {
        context.read<DocumentProvider>().init(auth.currentUser!.colocId!);
      }
    });
  }

  Future<void> pickAndUploadFile() async {
    try {
      debugPrint('DEBUG: Calling FilePicker.pickFiles()...');
      final result = await FilePicker.pickFiles();

      if (result == null) {
        debugPrint('DEBUG: File selection was cancelled by user.');
        return;
      }

      final platformFile = result.files.single;
      debugPrint(
        'DEBUG: File selected: ${platformFile.name} | Path: ${platformFile.path}',
      );

      if (platformFile.path == null) {
        debugPrint('ERROR: platformFile.path is null');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Erreur: Impossible d\'accéder au fichier sur ce support.',
              ),
            ),
          );
        }
        return;
      }

      final file = File(platformFile.path!);
      final fileName = platformFile.name;
      final auth = context.read<AuthProvider>();
      final docProvider = context.read<DocumentProvider>();

      // Picker category dialog
      debugPrint('DEBUG: Opening category selection dialog...');
      final category = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sélectionner une catégorie'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['Factures', 'Contrats', 'Photos', 'Autres']
                .map(
                  (cat) => ListTile(
                    title: Text(cat),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pop(context, cat),
                  ),
                )
                .toList(),
          ),
        ),
      );

      if (category == null) {
        debugPrint('DEBUG: Category selection cancelled.');
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Envoi de $fileName en cours...')),
        );
      }

      debugPrint('DEBUG: Starting upload to Firebase...');
      await docProvider.uploadDocument(
        file: file,
        title: fileName,
        colocId: auth.currentUser!.colocId!,
        category: category,
        uploadedById: auth.currentUser!.id,
        uploaderName: auth.currentUser!.name,
      );

      debugPrint('DEBUG: Upload successful!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document ajouté avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('FATAL ERROR in pickAndUploadFile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur critique: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docProvider = context.watch<DocumentProvider>();
    final coloc = context.watch<ColocationProvider>();
    final documents = docProvider.documents;

    // Calculate total size
    final totalSizeBytes = documents.fold(0, (sum, doc) => sum + doc.size);
    final totalSizeMb = totalSizeBytes / (1024 * 1024);

    return Container(
      color: const Color(0xFFF4F7FB),
      child: Stack(
        children: [
          // ── Header (Purple) ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeaderButton(
                        Icons.arrow_back_ios_new,
                        () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          const Text(
                            'Documents',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${documents.length} fichiers - ${totalSizeMb.toStringAsFixed(1)} Mo',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildHeaderButton(Icons.search, () {}),
                          const SizedBox(width: 8),
                          _buildHeaderButton(Icons.list, () {}),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Filter Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Tous', documents.length),
                        _buildFilterChip(
                          'Factures',
                          documents
                              .where((d) => d.category == 'Factures')
                              .length,
                        ),
                        _buildFilterChip(
                          'Contrats',
                          documents
                              .where((d) => d.category == 'Contrats')
                              .length,
                        ),
                        _buildFilterChip(
                          'Photos',
                          documents.where((d) => d.category == 'Photos').length,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Grid content ──
          Positioned.fill(
            top: 210,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${documents.length} fichiers',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(
                              Icons.swap_vert,
                              size: 16,
                              color: Color(0xFF8B5CF6),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(Icons.keyboard_arrow_down, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  docProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.85,
                              ),
                          itemCount: documents.length,
                          itemBuilder: (context, index) {
                            return _buildDocCard(
                              documents[index],
                              coloc.members,
                            );
                          },
                        ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected =
        context.watch<DocumentProvider>().selectedCategory == label;
    return GestureDetector(
      onTap: () => context.read<DocumentProvider>().setCategory(label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF97316)
              : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocCard(DocumentModel doc, List<dynamic> members) {
    Color typeColor;
    String typeLabel;
    IconData icon;

    switch (doc.extension.toLowerCase()) {
      case 'pdf':
        typeColor = const Color(0xFF8B5CF6);
        typeLabel = 'PDF';
        icon = Icons.description;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'img':
        typeColor = const Color(0xFF10B981);
        typeLabel = 'IMG';
        icon = Icons.image;
        break;
      case 'xls':
      case 'xlsx':
        typeColor = const Color(0xFF0D9488);
        typeLabel = 'XLS';
        icon = Icons.table_chart;
        break;
      default:
        typeColor = const Color(0xFF3B82F6);
        typeLabel = 'DOC';
        icon = Icons.article;
    }

    final sizeText = doc.size > 1024 * 1024
        ? '${(doc.size / (1024 * 1024)).toStringAsFixed(1)} Mo'
        : '${(doc.size / 1024).toStringAsFixed(0)} Ko';

    return GestureDetector(
      onTap: () async {
        final url = Uri.tryParse(doc.fileUrl);
        if (url == null || doc.fileUrl.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lien du document invalide.')),
            );
          }
          return;
        }

        try {
          final launched = await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
          );

          if (!launched && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Impossible d’ouvrir le document.')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Erreur à l’ouverture: $e')));
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Icon section
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Icon(icon, size: 40, color: typeColor),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        typeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details section
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: typeColor.withOpacity(0.2),
                        child: Text(
                          doc.uploaderName[0],
                          style: TextStyle(
                            fontSize: 8,
                            color: typeColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          doc.uploaderName,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMM. yyyy', 'fr').format(doc.uploadDate),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        sizeText,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
