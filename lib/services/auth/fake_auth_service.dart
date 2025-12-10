// lib/services/auth/fake_auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:tailorpro/models/user_model.dart';

/// 🧠 Custom error type for clarity in UI
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// 💼 Local-only auth layer (simulates Firebase Auth + Firestore)
class FakeAuthService {
  static const String _usersKey = 'fake_users_db';
  static const String _currentUserKey = 'fake_current_user';
  final _uuid = const Uuid();

  // ──────────────────────────────────────────────
  /// 🧱 Register a new user
  Future<UserModel> registerUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getAllUsers();

    if (users.any((u) => u.email.toLowerCase() == user.email.toLowerCase())) {
      throw AuthException('Email already exists');
    }

    // ✅ Create realistic unique user record
    final newUser = user.copyWith(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      password: _mockHash(user.password),
    );

    users.add(newUser);

    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );

    // Also set as logged in user
    await prefs.setString(_currentUserKey, jsonEncode(newUser.toJson()));

    return newUser;
  }

  // ──────────────────────────────────────────────
  /// 🔐 Login simulation
  Future<UserModel> login(String email, String password) async {
    final users = await _getAllUsers();
    final hashed = _mockHash(password);

    try {
      final user = users.firstWhere(
        (u) =>
            u.email.toLowerCase() == email.toLowerCase() &&
            u.password == hashed,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));

      return user;
    } catch (_) {
      throw AuthException('Invalid email or password');
    }
  }

  // ──────────────────────────────────────────────
  /// 🚪 Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // ──────────────────────────────────────────────
  /// 👤 Get currently logged in user
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_currentUserKey);
    if (data == null) return null;

    try {
      final Map<String, dynamic> decoded =
          jsonDecode(data) as Map<String, dynamic>;
      return UserModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  // ──────────────────────────────────────────────
  /// 🛠️ Update user (e.g., profile changes)
  Future<void> updateUser(UserModel updatedUser) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getAllUsers();

    final index = users.indexWhere((u) => u.id == updatedUser.id);
    if (index == -1) throw AuthException('User not found');

    users[index] = updatedUser;
    await prefs.setString(
        _usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    await prefs.setString(_currentUserKey, jsonEncode(updatedUser.toJson()));
  }

  // ──────────────────────────────────────────────
  /// 🧹 For testing only — clear all data
  Future<void> clearAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usersKey);
    await prefs.remove(_currentUserKey);
  }

  // ──────────────────────────────────────────────
  /// 📦 Internal: get all users
  Future<List<UserModel>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_usersKey);
    if (data == null) return [];

    final dynamic decoded = jsonDecode(data);
    if (decoded is! List) return [];

    // ✅ Explicitly cast each entry to Map<String, dynamic>
    return decoded
        .whereType<Map>() // ensure map-like objects
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // ──────────────────────────────────────────────
  /// 🧩 Mock password hashing (for realism only)
  String _mockHash(String input) {
    final base = utf8.encode(input);
    final encoded = base64UrlEncode(base);
    return encoded.split('').reversed.join(); // reverse for obfuscation
  }
}
