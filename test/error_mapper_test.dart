// Uses flutter_test, available through the existing flutter_test dev dependency.
// No mockito/mocktail dev dependency is required: DioException/Response are real
// objects, so no generated mocks are needed.

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/network/error_mapper.dart';
import 'package:velora_app/core/network/exceptions.dart';

DioException _responseError({int? status, Object? data}) {
  final requestOptions = RequestOptions(path: '/probe');
  return DioException(
    requestOptions: requestOptions,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: requestOptions,
      statusCode: status,
      data: data,
    ),
  );
}

void main() {
  group('mapDioException network errors', () {
    test('maps every timeout/connection error type to a network exception', () {
      for (final type in <DioExceptionType>[
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        final requestOptions = RequestOptions(path: '/probe');
        final AppException error = mapDioException(
          DioException(requestOptions: requestOptions, type: type),
        );

        expect(error.isNetwork, isTrue, reason: 'type: $type');
        expect(
          error.message,
          'No connection. Check your internet and try again.',
        );
      }
    });

    test('treats any response as online even for a timeout type', () {
      final requestOptions = RequestOptions(path: '/probe');
      final AppException error = mapDioException(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.receiveTimeout,
          response: Response<Object?>(
            requestOptions: requestOptions,
            statusCode: 200,
            data: <String, dynamic>{'message': 'ok'},
          ),
        ),
      );

      expect(error.isNetwork, isFalse);
      expect(error.status, 200);
    });

    test('maps an underlying SocketException to a network exception', () {
      final AppException error = mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/probe'),
          error: const SocketException('offline'),
        ),
      );

      expect(error.isNetwork, isTrue);
      expect(error.status, isNull);
      expect(error.fieldErrors, isEmpty);
    });
  });

  group('mapDioException backend envelope', () {
    test('uses message and stringified fieldErrors from the response body', () {
      final AppException error = mapDioException(
        _responseError(
          status: 400,
          data: <String, dynamic>{
            'message': 'Invalid registration details',
            'fieldErrors': <String, dynamic>{
              'email': 'Already in use',
              'age': 18,
            },
          },
        ),
      );

      expect(error.isNetwork, isFalse);
      expect(error.status, 400);
      expect(error.message, 'Invalid registration details');
      expect(
        error.fieldErrors,
        equals(<String, String>{'email': 'Already in use', 'age': '18'}),
      );
    });

    test('ignores non-map response data', () {
      final AppException error = mapDioException(
        _responseError(status: 503, data: 'down'),
      );

      expect(error.message, 'The VELORA server is temporarily unavailable.');
      expect(error.fieldErrors, isEmpty);
    });

    test(
      'falls back to a status message when the envelope message is empty',
      () {
        final AppException error = mapDioException(
          _responseError(status: 404, data: <String, dynamic>{'message': ''}),
        );

        expect(error.message, 'We could not find what you were looking for.');
      },
    );
  });

  group('mapDioException status fallbacks', () {
    test('maps known status codes to stable user-facing messages', () {
      final Map<int, String> expectations = <int, String>{
        400: 'That request could not be completed. Please review your details.',
        401: 'Session expired. Please sign in again.',
        403: 'You do not have permission to do that.',
        404: 'We could not find what you were looking for.',
        409: 'This bike is already booked for part of the requested period.',
        500: 'The VELORA server is temporarily unavailable.',
        503: 'The VELORA server is temporarily unavailable.',
      };

      expectations.forEach((int status, String message) {
        final AppException error = mapDioException(
          _responseError(status: status),
        );
        expect(error.message, message, reason: 'status: $status');
        expect(error.status, status);
        expect(error.isNetwork, isFalse);
      });
    });

    test('uses a generic message for unknown status codes', () {
      final AppException error = mapDioException(_responseError(status: 418));

      expect(error.message, 'Something went wrong. Please try again.');
    });
  });
}
