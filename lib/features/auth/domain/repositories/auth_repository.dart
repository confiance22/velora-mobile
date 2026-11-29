import 'package:velora_app/features/auth/domain/models/user.dart';

abstract class AuthRepository {
  Future<User> login({required String email, required String password});

  Future<User> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  });

  Future<User> currentUser();

  Future<void> logout();

  Future<bool> hasToken();
}
