import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:velora_app/features/auth/domain/models/user.dart';

part 'auth_state.freezed.dart';

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool initialized,
    User? user,
    String? error,
  }) = _AuthState;
}
