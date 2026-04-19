import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;

  AuthProvider() {
    // Listen to Firebase Auth state changes (now Firestore-enriched)
    _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get hasColoc => _currentUser?.hasColoc ?? false;
  String? get colocId => _currentUser?.colocId;

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.signInWithGoogle();
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.login(email, password);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.register(name, email, password);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Called after the user creates/joins a coloc so the in-memory user
  /// reflects the new role & colocId without an extra Firestore read.
  void refreshUser(UserModel updatedUser) {
    _currentUser = updatedUser;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? photoUrl}) async {
    await _authService.updateProfile(name: name, photoUrl: photoUrl);
    // authStateChanges will trigger a refresh of _currentUser automatically
  }

  Future<UserModel?> refreshCurrentUser() async {
    final refreshed = await _authService.getCurrentUserDoc();
    if (refreshed != null) {
      _currentUser = refreshed;
      notifyListeners();
    }
    return _currentUser;
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}
