import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

/// Offline stand-in for the Supabase auth.
///
/// Accepts any email and password, except the password `wrong`, which fails
/// with invalid credentials so the error path can be tried out.
class MockAuthRepository() implements AuthRepository {
  static const _latency = Duration(milliseconds: 500);
  static const _session = Session(
    accessToken: 'mock-access-token',
    refreshToken: 'mock-refresh-token',
  );

  @override
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (password == 'wrong') {
      return const Result.error(
        AuthFailure(.invalidCredentials, 'mock wrong password'),
      );
    }
    return const Result.ok(_session);
  }

  @override
  Future<Result<Session?>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future<void>.delayed(_latency);
    return const Result.ok(_session);
  }

  @override
  Future<Result<void>> signOut() async {
    await Future<void>.delayed(_latency);
    return const Result.ok(null);
  }
}
