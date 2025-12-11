// import 'dart:async';
// import 'package:shared_preferences/shared_preferences.dart';

// class AuthService {
//   static const String _userRoleKey = 'user_role';
//   static const String _userEmailKey = 'user_email';
//   static const String _isLoggedInKey = 'is_logged_in';

//   /// Register user (mocked)
//   Future<bool> registerUser({
//     required String role,
//     required String email,
//     required String password,
//   }) async {
//     // Simulate network delay
//     await Future<void>.delayed(const Duration(seconds: 2));

//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_userRoleKey, role);
//     await prefs.setString(_userEmailKey, email);
//     await prefs.setBool(_isLoggedInKey, true);

//     return true; // Success
//   }

//   /// Login user (mocked)
//   Future<bool> loginUser({
//     required String email,
//     required String password,
//   }) async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedEmail = prefs.getString(_userEmailKey);

//     if (savedEmail == email) {
//       await prefs.setBool(_isLoggedInKey, true);
//       return true;
//     }
//     return false;
//   }

//   /// Logout user
//   Future<void> logoutUser() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//   }

//   /// Check if logged in
//   Future<bool> isLoggedIn() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_isLoggedInKey) ?? false;
//   }

//   /// Get current role
//   Future<String?> getUserRole() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userRoleKey);
//   }
// }
