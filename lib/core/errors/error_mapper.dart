import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_exception.dart';

AppException mapToAppException(Object error) {
  if (error is AppException) return error;

  final text = error.toString().toLowerCase();

  if (error is SocketException ||
      error is TimeoutException ||
      text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('network is unreachable') ||
      text.contains('connection closed')) {
    return const NetworkException();
  }

  if (error is PostgrestException) {
    return ServerException(error.message);
  }

  if (error is AuthException) {
    return ServerException(error.message);
  }

  return UnknownException(error.toString());
}

String getErrorMessage(Object error) {
  return mapToAppException(error).message;
}