import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/entities/sign_up_result.dart';
import 'package:flutter_auth_template/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

/// Offline stand-in for the Supabase auth.
///
/// Accepts any email and password, except the password `wrong`, which fails
/// with invalid credentials so the error path can be tried out.
class MockAuthRepository(final SessionRepository _sessionRepository)
    implements AuthRepository {
  static const _latency = Duration(milliseconds: 500);
  static const _session = Session(
    accessToken: 'mock-access-token',
    refreshToken: 'mock-refresh-token',
  );

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (password == 'wrong') {
      return const Result.error(
        AuthFailure(.invalidCredentials, 'mock wrong password'),
      );
    }
    await _sessionRepository.save(_session);
    return const Result.ok(null);
  }

  @override
  Future<Result<SignUpResult>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future<void>.delayed(_latency);
    await _sessionRepository.save(_session);
    return const Result.ok(SignedUp());
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(_latency);
    await _sessionRepository.clear();
  }
}
