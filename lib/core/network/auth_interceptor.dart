import 'package:dio/dio.dart';

import 'package:velora_app/core/router/app_router.dart';
import 'package:velora_app/core/storage/app_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;
    final isAuthRequest =
        path.contains('/auth/login') || path.contains('/auth/register');
    if (err.response?.statusCode == 401 && !isAuthRequest) {
      await _tokenStorage.clear();
      goToLogin();
    }
    handler.next(err);
  }
}
