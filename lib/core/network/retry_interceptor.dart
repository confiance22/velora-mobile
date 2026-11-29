import 'dart:io';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio);

  final Dio _dio;
  static const int _maxRetries = 2;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempts = options.extra['veloraRetryCount'] as int? ?? 0;
    if (options.method.toUpperCase() != 'GET' ||
        attempts >= _maxRetries ||
        !_isBlip(err)) {
      handler.next(err);
      return;
    }

    options.extra['veloraRetryCount'] = attempts + 1;
    await Future<void>.delayed(Duration(milliseconds: 350 * (attempts + 1)));
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isBlip(DioException error) {
    return error.response == null &&
        (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.sendTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError ||
            error.error is SocketException);
  }
}
