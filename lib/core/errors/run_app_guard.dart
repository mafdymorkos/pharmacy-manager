import 'error_mapper.dart';

Future<T> runAppGuard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (e, st) {
    Error.throwWithStackTrace(mapToAppException(e), st);
  }
}