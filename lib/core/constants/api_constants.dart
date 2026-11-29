class ApiConstants {
  const ApiConstants._();

  static const String _defaultBaseUrl = 'https://velora-backend.fly.dev/api';
  static const String rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  static String get baseUrl {
    final uri = Uri.parse(rawBaseUrl);
    if (!uri.isScheme('https')) {
      throw StateError(
        'API_BASE_URL must be an HTTPS URL. Received: $rawBaseUrl',
      );
    }
    return rawBaseUrl.replaceAll(RegExp(r'/+$'), '');
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
