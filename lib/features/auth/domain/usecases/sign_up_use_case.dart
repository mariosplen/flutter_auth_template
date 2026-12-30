import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/entities/sign_up_result.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

/// Signs up and saves the session, unless the email has to be confirmed first.
class SignUpUseCase({
  required final AuthRepository _authRepository,
  required final SessionRepository _sessionRepository,
}) {
  Future<Result<SignUpResult>> call({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await _authRepository.signUp(
      email: email,
      password: password,
      name: name,
    );
    switch (result) {
      case Ok(value: final session?):
        await _sessionRepository.save(session);
        return const Result.ok(SignedUp());
      case Ok():
        return const Result.ok(ConfirmationRequired());
      case Err(:final failure):
        return Result.error(failure);
    }
  }
}
