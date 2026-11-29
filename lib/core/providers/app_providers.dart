import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:velora_app/core/network/api_client.dart';
import 'package:velora_app/core/storage/app_storage.dart';

final appStorageProvider = Provider<AppStorage>((ref) => AppStorage());

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(ref.read(appStorageProvider));
});

final dioProvider = Provider<Dio>((ref) => Dio());

final apiClientProvider = Provider<ApiClient>((ref) {
  return DioApiClient(ref.read(dioProvider), ref.read(tokenStorageProvider));
});

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>(
  (ref) {
    return ThemeModeController(ref.read(appStorageProvider));
  },
);

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._storage) : super(ThemeMode.light);

  final AppStorage _storage;

  Future<void> load() async {
    final value = await _storage.read(AppStorage.themeKey);
    state = switch (value) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _storage.write(AppStorage.themeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }

  Future<void> toggle() async {
    await set(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}
