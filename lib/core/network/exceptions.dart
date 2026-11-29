class AppException implements Exception {
  const AppException(
    this.message, {
    this.status,
    this.fieldErrors = const <String, String>{},
    this.isNetwork = false,
  });

  final String message;
  final int? status;
  final Map<String, String> fieldErrors;
  final bool isNetwork;

  @override
  String toString() => 'AppException(status: $status, message: $message)';
}
