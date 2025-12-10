// lib/services/auth/fake_auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailorpro/models/user_model.dart';

class FakeAuthService {
  static const String _usersKey = 'fake_users_db';

  /// 🧩 Register a new user (mocked local storage)
  Future<void> registerUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getAllUsers();

    // Prevent duplicate emails
    if (users.any((u) => u.email.toLowerCase() == user.email.toLowerCase())) {
      throw Exception('Email already exists');
    }

    users.add(user);

    final jsonList = users.map((u) => u.toJson()).toList();
    await prefs.setString(_usersKey, jsonEncode(jsonList));
  }

  /// 🔐 Login with email + password
  Future<UserModel?> login(String email, String password) async {
    final users = await _getAllUsers();
    try {
      return users.firstWhere(
        (u) =>
            u.email.toLowerCase() == email.toLowerCase() &&
            u.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  /// 📦 Retrieve all locally stored mock users
  Future<List<UserModel>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);

    if (data == null) return [];

    final dynamic decoded = jsonDecode(data); // 👈 explicitly typed as dynamic
    if (decoded is! List) return [];

    return decoded.map<UserModel>((dynamic item) {
      if (item is Map<String, dynamic>) {
        return UserModel.fromJson(item);
      } else if (item is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(item));
      }

      // Defensive fallback (should never happen)
      return UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        email: '',
        password: '',
        role: UserRole.client,
        phone: '',
        createdAt: DateTime.now(),
      );
    }).toList();
  }

  /// 🧹 Clear all mock users (for development/testing)
  Future<void> clearAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usersKey);
  }
}
