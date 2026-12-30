import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/error/result.dart';

/// Talks to the auth server. It doesn't store the session, the use cases do.
abstract interface class AuthRepository {
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  });

  /// The session is null when the user has to confirm their email first.
  Future<Result<Session?>> signUp({
    required String email,
    required String password,
    required String name,
  });

  Future<Result<void>> signOut();
}
