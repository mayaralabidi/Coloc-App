import 'package:cloud_firestore/cloud_firestore.dart';

class DocumentModel {
  final String id;
  final String title;
  final String fileUrl;
  final String storagePath;
  final String uploadedById;
  final String uploaderName;
  final DateTime uploadDate;
  final String colocId;
  final String category; // 'Factures', 'Contrats', 'Photos', etc.
  final int size; // Size in bytes
  final String extension; // 'pdf', 'img', 'xls', 'doc'

  DocumentModel({
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.storagePath,
    required this.uploadedById,
    required this.uploaderName,
    required this.uploadDate,
    required this.colocId,
    required this.category,
    required this.size,
    required this.extension,
  });

  factory DocumentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DocumentModel(
      id: doc.id,
      title: data['title'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      storagePath: data['storagePath'] ?? '',
      uploadedById: data['uploadedById'] ?? '',
      uploaderName: data['uploaderName'] ?? 'Inconnu',
      uploadDate: (data['uploadDate'] as Timestamp).toDate(),
      colocId: data['colocId'] ?? '',
      category: data['category'] ?? 'Tous',
      size: data['size'] ?? 0,
      extension: data['extension'] ?? 'pdf',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'fileUrl': fileUrl,
      'storagePath': storagePath,
      'uploadedById': uploadedById,
      'uploaderName': uploaderName,
      'uploadDate': Timestamp.fromDate(uploadDate),
      'colocId': colocId,
      'category': category,
      'size': size,
      'extension': extension,
    };
  }
}
