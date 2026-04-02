import '../models/user_model.dart';
import 'dart:math';

class AuthService {
  Future<UserModel> login(String email, String password) async {
    // Mock login
    await Future.delayed(const Duration(seconds: 1));
    return UserModel(
      id: "u1",
      name: "Jean Dupont",
      email: email,
      avatarUrl: "https://i.pravatar.cc/150?u=a042581f4e29026024d",
    );
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
