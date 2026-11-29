import 'package:velora_app/core/network/api_client.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/features/auth/domain/models/auth_response.dart';
import 'package:velora_app/features/auth/domain/models/user.dart';
import 'package:velora_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._tokenStorage);

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  @override
  Future<User> login({required String email, required String password}) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: <String, dynamic>{'email': email, 'password': password},
    );
    final auth = AuthResponse.fromJson(response);
    await _tokenStorage.save(auth.token);
    return auth.user;
  }

  @override
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/auth/register',
      data: <String, dynamic>{
        'fullName': fullName,
        'email': email,
        'password': password,
        'phone': phone,
      },
    );
    final auth = AuthResponse.fromJson(response);
    await _tokenStorage.save(auth.token);
    return auth.user;
  }

  @override
  Future<User> currentUser() async {
    final response = await _api.get<Map<String, dynamic>>('/auth/me');
    return User.fromJson(response);
  }

  @override
  Future<void> logout() => _tokenStorage.clear();

  @override
  Future<bool> hasToken() => _tokenStorage.hasToken();
}
