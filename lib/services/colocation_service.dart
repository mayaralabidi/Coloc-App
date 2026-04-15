import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/colocation_model.dart';
import '../models/user_model.dart';

class ColocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Invite code generator (6 uppercase alphanumeric chars) ──────────────
  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  // ── Create a new colocation (caller becomes admin) ──────────────────────
  Future<ColocationModel> createColocation({
    required String name,
    required UserModel admin,
  }) async {
    final inviteCode = _generateCode();

    // Create colocation doc
    final colocRef = _db.collection('colocations').doc();
    final coloc = ColocationModel(
      id: colocRef.id,
      name: name,
      inviteCode: inviteCode,
      adminId: admin.id,
      memberIds: [admin.id],
      createdAt: DateTime.now(),
    );
    await colocRef.set(coloc.toMap());

    // Update user doc: role=admin, colocId
    await _db.collection('users').doc(admin.id).update({
      'role': 'admin',
      'colocId': colocRef.id,
    });

    return coloc;
  }

  // ── Join an existing colocation via invite code ─────────────────────────
  Future<ColocationModel> joinColocation({
    required String inviteCode,
    required UserModel user,
  }) async {
    final query = await _db
        .collection('colocations')
        .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw Exception('Code d\'invitation invalide.');
    }

    final colocDoc = query.docs.first;
    final colocId = colocDoc.id;

    // Add user to memberIds
    await colocDoc.reference.update({
      'memberIds': FieldValue.arrayUnion([user.id]),
    });

    // Update user doc: role=member, colocId
    await _db.collection('users').doc(user.id).update({
      'role': 'member',
      'colocId': colocId,
    });

    return ColocationModel.fromFirestore(
      await colocDoc.reference.get(),
    );
  }

  // ── Get colocation by ID ────────────────────────────────────────────────
  Future<ColocationModel?> getColocation(String colocId) async {
    final doc = await _db.collection('colocations').doc(colocId).get();
    if (!doc.exists) return null;
    return ColocationModel.fromFirestore(doc);
  }

  // ── Stream of members for a colocation ─────────────────────────────────
  Stream<List<UserModel>> getMembersStream(String colocId) {
    return _db
        .collection('users')
        .where('colocId', isEqualTo: colocId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  // ── Remove a member (admin action) ──────────────────────────────────────
  Future<void> removeMember({
    required String colocId,
    required String memberId,
  }) async {
    await _db.collection('colocations').doc(colocId).update({
      'memberIds': FieldValue.arrayRemove([memberId]),
    });
    await _db.collection('users').doc(memberId).update({
      'role': 'member',
      'colocId': null,
    });
  }

  // ── Regenerate invite code (admin action) ───────────────────────────────
  Future<String> regenerateInviteCode(String colocId) async {
    final newCode = _generateCode();
    await _db.collection('colocations').doc(colocId).update({
      'inviteCode': newCode,
    });
    return newCode;
  }

  // ── Update user role (admin action) ────────────────────────────────────
  Future<void> updateUserRole({
    required String userId,
    required String newRole,
  }) async {
    await _db.collection('users').doc(userId).update({
      'role': newRole,
    });
  }
}
