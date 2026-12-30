import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

/// Signs in and saves the session.
class SignInUseCase({
  required final AuthRepository _authRepository,
  required final SessionRepository _sessionRepository,
}) {
  Future<Result<void>> call({
    required String email,
    required String password,
  }) async {
    final result = await _authRepository.signIn(
      email: email,
      password: password,
    );
    switch (result) {
      case Ok(value: final session):
        await _sessionRepository.save(session);
        return const Result.ok(null);
      case Err(:final failure):
        return Result.error(failure);
    }
  }
}
