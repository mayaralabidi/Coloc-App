import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String role; // 'admin' | 'member'
  final String? colocId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.role = 'member',
    this.colocId,
  });

  bool get isAdmin => role == 'admin';
  bool get hasColoc => colocId != null && colocId != 'null' && colocId!.trim().isNotEmpty;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? 'Utilisateur',
      email: data['email'] ?? '',
      avatarUrl: data['avatarUrl'],
      role: data['role'] ?? 'member',
      colocId: data['colocId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'role': role,
      'colocId': colocId,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? role,
    String? colocId,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      colocId: colocId ?? this.colocId,
    );
  }
}
