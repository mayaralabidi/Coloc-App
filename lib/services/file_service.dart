import '../models/document_model.dart';

class FileService {
  Future<List<DocumentModel>> fetchDocuments() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      DocumentModel(
        id: "d1",
        title: "Bail_Location_2023.pdf",
        fileUrl: "https://example.com/bail.pdf",
        uploadedById: "u1",
        uploadDate: DateTime.now().subtract(const Duration(days: 30)),
      ),
      DocumentModel(
        id: "d2",
        title: "Quittance_Loyer_Mars.pdf",
        fileUrl: "https://example.com/quittance.pdf",
        uploadedById: "u2",
        uploadDate: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
}
