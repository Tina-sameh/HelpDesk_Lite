class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  final String message;
  final int? statusCode;
  final Object? originalError;

  factory ApiException.fromDioError(Object error) {
    if (error is Exception) {
      final message = error.toString().replaceFirst('Exception: ', '');
      return ApiException(message: message, originalError: error);
    }
    return ApiException(message: 'An unexpected error occurred.', originalError: error);
  }

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException({super.message = 'No internet connection. Please try again.'});
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException({super.message = 'Session expired. Please log in again.'})
      : super(statusCode: 401);
}

class NotFoundException extends ApiException {
  const NotFoundException({super.message = 'The requested resource was not found.'})
      : super(statusCode: 404);
}

class ValidationException extends ApiException {
  const ValidationException({
    required super.message,
    this.fieldErrors = const {},
  }) : super(statusCode: 422);

  final Map<String, String> fieldErrors;
}

class ServerException extends ApiException {
  const ServerException({super.message = 'Server error. Please try again later.'})
      : super(statusCode: 500);
}
