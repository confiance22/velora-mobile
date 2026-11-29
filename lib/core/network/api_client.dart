import 'package:dio/dio.dart';

import 'package:velora_app/core/constants/api_constants.dart';
import 'package:velora_app/core/network/auth_interceptor.dart';
import 'package:velora_app/core/network/error_mapper.dart';
import 'package:velora_app/core/network/exceptions.dart';
import 'package:velora_app/core/network/network_status.dart';
import 'package:velora_app/core/network/retry_interceptor.dart';
import 'package:velora_app/core/storage/app_storage.dart';

abstract class ApiClient {
  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters});

  Future<T> post<T>(String path, {Object? data});

  Future<T> patch<T>(String path, {Object? data});
}

class DioApiClient implements ApiClient {
  DioApiClient(this._dio, TokenStorage tokenStorage) {
    _dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: const <String, dynamic>{'Accept': 'application/json'},
    );
    _dio.interceptors
      ..add(AuthInterceptor(tokenStorage))
      ..add(RetryInterceptor(_dio));
  }

  final Dio _dio;

  @override
  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters}) {
    return _guard(() => _dio.get<T>(path, queryParameters: queryParameters));
  }

  @override
  Future<T> post<T>(String path, {Object? data}) {
    return _guard(() => _dio.post<T>(path, data: data));
  }

  @override
  Future<T> patch<T>(String path, {Object? data}) {
    return _guard(() => _dio.patch<T>(path, data: data));
  }

  Future<T> _guard<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      setOffline(false);
      return response.data as T;
    } on DioException catch (error) {
      final mapped = mapDioException(error);
      setOffline(mapped.isNetwork);
      throw mapped;
    } on AppException catch (error) {
      setOffline(error.isNetwork);
      rethrow;
    }
  }
}
