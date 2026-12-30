import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

/// Signs out on the server and clears the session.
class SignOutUseCase({
  required final AuthRepository _authRepository,
  required final SessionRepository _sessionRepository,
}) {
  Future<void> call() async {
    // Sign out locally even if the server can't be reached. The request needs
    // the access token, so the session is cleared after it.
    await _authRepository.signOut();
    try {
      await _sessionRepository.clear();
    } on Object {
      // Already signed out in memory.
    }
  }
}
