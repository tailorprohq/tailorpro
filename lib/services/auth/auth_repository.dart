// lib/services/auth/auth_repository.dart
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/services/auth/fake_auth_service.dart';

class AuthRepository {
  final FakeAuthService _fakeService = FakeAuthService();

  Future<void> register(UserModel user) => _fakeService.registerUser(user);

  Future<UserModel?> login(String email, String password) =>
      _fakeService.login(email, password);

  Future<void> clearAll() => _fakeService.clearAllUsers();
}
