import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // ✅ Register user (simulate)
  Future<bool> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email);
    await prefs.setString('userPhone', phone);
    await prefs.setString('userRole', role);
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userPassword', password);
    await prefs.setBool('registrationComplete', true); // ✅ Added
    return true;
  }

  // ✅ Login user
  Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('userEmail');
    final savedPassword = prefs.getString('userPassword');

    if (savedEmail == email && savedPassword == password) {
      await prefs.setBool('isLoggedIn', true);
      return true;
    }
    return false;
  }

  // ✅ Check login state
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // ✅ Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
  }

  // ✅ Fetch user details
  Future<Map<String, String?>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return <String, String?>{
      'name': prefs.getString('userName'),
      'email': prefs.getString('userEmail'),
      'role': prefs.getString('userRole'),
      'phone': prefs.getString('userPhone'),
    };
  }

  // ✅ New flags for onboarding & registration tracking
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboardingComplete') ?? false;
  }

  Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingComplete', true);
  }

  Future<bool> isRegistrationComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('registrationComplete') ?? false;
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
