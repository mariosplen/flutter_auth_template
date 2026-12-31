import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_auth_template/core/logging/talker.dart';

/// Creates the Dio client for Supabase.
Dio createDio({required String url, required String publishableKey}) {
  if (url.isEmpty || publishableKey.isEmpty) {
    throw StateError(
      'SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY is missing. '
      'Run the app with --dart-define-from-file=env/dev.json.',
    );
  }
  final dio = Dio(
    BaseOptions(
      baseUrl: url,
      headers: {'apikey': publishableKey},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  if (kDebugMode) dio.interceptors.add(httpLogger);
  return dio;
}
