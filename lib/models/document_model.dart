class DocumentModel {
  final String id;
  final String title;
  final String fileUrl;
  final String uploadedById;
  final DateTime uploadDate;

  DocumentModel({
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.uploadedById,
    required this.uploadDate,
  });
}
