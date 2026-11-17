class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic errors;

  ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => message;
}

class SessionExpiredException extends ApiException {
  SessionExpiredException([
    String message = 'Sesi telah berakhir. Silakan login kembali.',
  ]) : super(message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  ForbiddenException([
    String message = 'Akses ditolak: Anda tidak memiliki izin.',
  ]) : super(message, statusCode: 403);
}
