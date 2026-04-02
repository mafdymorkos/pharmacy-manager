sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'لا يوجد اتصال بالإنترنت']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'حدث خطأ من قاعدة البيانات أو السيرفر']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'حدث خطأ غير متوقع']);
}