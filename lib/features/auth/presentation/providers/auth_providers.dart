import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:velora_app/core/network/exceptions.dart';
import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:velora_app/features/auth/domain/models/user.dart';
import 'package:velora_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:velora_app/features/auth/presentation/models/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.read(apiClientProvider),
    ref.read(tokenStorageProvider),
  );
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(
      ref.read(authRepositoryProvider),
      ref.read(appStorageProvider),
    );
  },
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository, this._storage) : super(const AuthState());

  final AuthRepository _repository;
  final AppStorage _storage;

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      if (await _repository.hasToken()) {
        final user = await _repository.currentUser();
        state = state.copyWith(user: user);
      } else {
        state = state.copyWith(user: null);
      }
    } catch (_) {
      await _repository.logout();
      state = state.copyWith(user: null);
    } finally {
      state = state.copyWith(isLoading: false, initialized: true);
    }
  }

  Future<User?> login(
    String email,
    String password, {
    bool remember = true,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.login(email: email, password: password);
      if (remember) {
        await _storage.write(AppStorage.rememberMeKey, 'true');
      } else {
        await _storage.delete(AppStorage.rememberMeKey);
      }
      state = state.copyWith(isLoading: false, user: user);
      return user;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: _message(error));
      return null;
    }
  }

  Future<User?> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      );
      await _storage.write(AppStorage.rememberMeKey, 'true');
      state = state.copyWith(isLoading: false, user: user);
      return user;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: _message(error));
      return null;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    await _storage.delete(AppStorage.rememberMeKey);
    state = state.copyWith(user: null, error: null);
  }

  void clearError() => state = state.copyWith(error: null);

  String _message(Object error) => error is AppException
      ? error.message
      : 'Unable to continue. Please try again.';
}
