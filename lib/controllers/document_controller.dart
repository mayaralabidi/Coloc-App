import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../services/file_service.dart';

class DocumentProvider with ChangeNotifier {
  final FileService _fileService = FileService();
  
  List<DocumentModel> _documents = [];
  bool _isLoading = false;
  StreamSubscription? _docsSub;
  String _selectedCategory = 'Tous';

  List<DocumentModel> get documents {
    if (_selectedCategory == 'Tous') return _documents;
    return _documents.where((doc) => doc.category == _selectedCategory).toList();
  }
  
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  void init(String colocId) {
    _docsSub?.cancel();
    _isLoading = true;
    notifyListeners();

    _docsSub = _fileService.getDocumentsStream(colocId).listen((data) {
      _documents = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _isLoading = false;
      notifyListeners();
    });
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> uploadDocument({
    required File file,
    required String title,
    required String colocId,
    required String category,
    required String uploadedById,
    required String uploaderName,
  }) async {
    await _fileService.uploadDocument(
      file: file,
      title: title,
      colocId: colocId,
      category: category,
      uploadedById: uploadedById,
      uploaderName: uploaderName,
    );
  }

  Future<void> deleteDocument(DocumentModel doc) async {
    await _fileService.deleteDocument(doc);
  }

  @override
  void dispose() {
    _docsSub?.cancel();
    super.dispose();
  }
}
