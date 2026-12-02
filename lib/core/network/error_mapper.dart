import 'dart:io';

import 'package:dio/dio.dart';

import 'exceptions.dart';

AppException mapDioException(DioException error) {
  final isNetwork = _isNetworkError(error);
  if (isNetwork) {
    return const AppException(
      'No connection. Check your internet and try again.',
      isNetwork: true,
    );
  }

  final response = error.response;
  final status = response?.statusCode;
  final data = response?.data;
  String? message;
  Map<String, String> fieldErrors = const <String, String>{};

  if (data is Map) {
    final rawMessage = data['message'];
    if (rawMessage != null) message = rawMessage.toString();
    final rawFields = data['fieldErrors'];
    if (rawFields is Map) {
      fieldErrors = <String, String>{
        for (final entry in rawFields.entries)
          entry.key.toString(): entry.value.toString(),
      };
    }
  }

  if (message == null || message.isEmpty) {
    final code = status ?? 0;
    message = switch (code) {
      400 => 'That request could not be completed. Please review your details.',
      401 => 'Session expired. Please sign in again.',
      403 => 'You do not have permission to do that.',
      404 => 'We could not find what you were looking for.',
      409 => 'This bike is already booked for part of the requested period.',
      >= 500 => 'The VELORA server is temporarily unavailable.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  return AppException(message, status: status, fieldErrors: fieldErrors);
}

bool _isNetworkError(DioException error) {
  // A server response of any status proves the connection is alive. Only a
  // failure before a response arrived is a connectivity failure.
  if (error.response != null) return false;
  return error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.sendTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.connectionError ||
      error.error is SocketException;
}
