import 'package:flutter/material.dart';
import '../models/colocation_model.dart';
import '../models/user_model.dart';
import '../services/colocation_service.dart';

class ColocationProvider with ChangeNotifier {
  final ColocationService _service = ColocationService();

  ColocationModel? _currentColoc;
  List<UserModel> _members = [];
  bool _isLoading = false;
  String? _error;

  ColocationModel? get currentColoc => _currentColoc;
  List<UserModel> get members => _members;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get inviteCode => _currentColoc?.inviteCode;

  // ── Load colocation data for logged-in user ──────────────────────────────
  Future<void> loadColocation(String colocId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentColoc = await _service.getColocation(colocId);
      if (_currentColoc != null) {
        _service.getMembersStream(colocId).listen((members) {
          _members = members;
          notifyListeners();
        });
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Create colocation (admin) ────────────────────────────────────────────
  Future<bool> createColocation({
    required String name,
    required UserModel admin,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentColoc = await _service.createColocation(
        name: name,
        admin: admin,
      );
      // Start listening to members
      _service.getMembersStream(_currentColoc!.id).listen((members) {
        _members = members;
        notifyListeners();
      });
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Join colocation (member) ─────────────────────────────────────────────
  Future<bool> joinColocation({
    required String inviteCode,
    required UserModel user,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentColoc = await _service.joinColocation(
        inviteCode: inviteCode,
        user: user,
      );
      _service.getMembersStream(_currentColoc!.id).listen((members) {
        _members = members;
        notifyListeners();
      });
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Remove member (admin only) ───────────────────────────────────────────
  Future<bool> removeMember(String memberId) async {
    if (_currentColoc == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await _service.removeMember(
        colocId: _currentColoc!.id,
        memberId: memberId,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Regenerate invite code (admin only) ──────────────────────────────────
  Future<String?> regenerateInviteCode() async {
    if (_currentColoc == null) return null;
    try {
      final newCode =
          await _service.regenerateInviteCode(_currentColoc!.id);
      _currentColoc = ColocationModel(
        id: _currentColoc!.id,
        name: _currentColoc!.name,
        inviteCode: newCode,
        adminId: _currentColoc!.adminId,
        memberIds: _currentColoc!.memberIds,
        createdAt: _currentColoc!.createdAt,
      );
      notifyListeners();
      return newCode;
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  // ── Update member role (admin only) ──────────────────────────────────────
  Future<bool> updateMemberRole(String memberId, String newRole) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.updateUserRole(
        userId: memberId,
        newRole: newRole,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _currentColoc = null;
    _members = [];
    _error = null;
    notifyListeners();
  }
}
