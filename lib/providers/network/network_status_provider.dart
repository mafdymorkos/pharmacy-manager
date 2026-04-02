import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

final networkStatusProvider = StreamProvider<bool>((ref) async* {
  final connection = InternetConnection();

  yield await connection.hasInternetAccess;

  yield* connection.onStatusChange.map(
    (status) => status == InternetStatus.connected,
  );
});