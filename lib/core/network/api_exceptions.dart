class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException({
    this.message = 'A network error occurred. Please check your connection.',
    this.statusCode,
  });

  @override
  String toString() => 'NetworkException(statusCode: $statusCode, message: $message)';
}

class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    this.message = 'A server error occurred. Please try again later.',
    this.statusCode,
  });

  @override
  String toString() => 'ServerException(statusCode: $statusCode, message: $message)';
}

class CacheException implements Exception {
  final String message;

  const CacheException({
    this.message = 'A cache error occurred.',
  });

  @override
  String toString() => 'CacheException(message: $message)';
}
