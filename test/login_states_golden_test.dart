import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/core/theme/app_theme.dart';
import 'package:velora_app/features/auth/domain/models/user.dart';
import 'package:velora_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:velora_app/features/auth/presentation/models/auth_state.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:velora_app/features/auth/presentation/screens/login_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  static const User user = User(
    id: 1,
    fullName: 'Demo Rider',
    email: 'rider@velora.com',
    role: 'USER',
  );

  @override
  Future<User> login({required String email, required String password}) async =>
      user;

  @override
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async => user;

  @override
  Future<User> currentUser() async => user;

  @override
  Future<void> logout() async {}

  @override
  Future<bool> hasToken() async => false;
}

class _FakeAppStorage extends AppStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> deleteAll() async => _values.clear();
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(AuthState state)
    : super(_FakeAuthRepository(), _FakeAppStorage()) {
    this.state = state;
  }

  void set(AuthState state) => this.state = state;
}

enum _LoginState { empty, filled, loading, error, offline }

String _stateName(_LoginState state) => switch (state) {
  _LoginState.empty => 'empty',
  _LoginState.filled => 'filled',
  _LoginState.loading => 'loading',
  _LoginState.error => 'error',
  _LoginState.offline => 'offline',
};

AuthState _initialState(_LoginState state) => switch (state) {
  _LoginState.loading => const AuthState(isLoading: true),
  _LoginState.error => const AuthState(error: 'Incorrect email or password'),
  _LoginState.offline => const AuthState(
    error: 'Connection timeout. Check your internet.',
  ),
  _ => const AuthState(),
};

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

Future<void> _pumpLogin(
  WidgetTester tester, {
  required Size size,
  required Brightness brightness,
  required _LoginState state,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => _FakeAuthController(_initialState(state)),
        ),
      ],
      child: MaterialApp(
        theme: brightness == Brightness.dark
            ? AppTheme.dark()
            : AppTheme.light(),
        builder: (context, child) {
          final media = MediaQuery.of(context)
              .copyWith(disableAnimations: true, alwaysUse24HourFormat: true);
          return MediaQuery(
            data: media,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const LoginScreen(),
      ),
    ),
  );
  await _pumpFrames(tester);

  if (state != _LoginState.empty) {
    // Set controller values directly: showing the soft keyboard changes
    // viewInsets and exercises AnimatedSize in ways unrelated to these stills.
    for (final entry in <MapEntry<int, String>>[
      const MapEntry<int, String>(0, 'rider@velora.com'),
      const MapEntry<int, String>(1, 'velora-rider-2026'),
    ]) {
      final controller = tester
          .widget<TextField>(find.byType(TextField).at(entry.key))
          .controller;
      final value = entry.value;
      controller?.value = controller.value.copyWith(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    await _pumpFrames(tester);
  }
}

void main() {
  const sizes = <Size>[Size(360, 800), Size(411, 891), Size(320, 640)];
  const brightnesses = <Brightness>[Brightness.light, Brightness.dark];
  const states = <_LoginState>[
    _LoginState.empty,
    _LoginState.filled,
    _LoginState.loading,
    _LoginState.error,
    _LoginState.offline,
  ];

  for (final size in sizes) {
    for (final brightness in brightnesses) {
      for (final state in states) {
        final name =
            'login_${_stateName(state)}_'
            '${brightness == Brightness.dark ? 'dark' : 'light'}_'
            '${size.width.toInt()}x${size.height.toInt()}';
        testWidgets(name, (tester) async {
          await _pumpLogin(
            tester,
            size: size,
            brightness: brightness,
            state: state,
          );
          await expectLater(
            find.byType(LoginScreen),
            matchesGoldenFile('../screenshots/mobile/$name.png'),
          );
        });
      }
    }
  }
}
