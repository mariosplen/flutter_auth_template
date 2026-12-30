import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/error/failures.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_auth_template/features/auth/data/mappers/session_response_mapper.dart';
import 'package:flutter_auth_template/features/auth/data/models/sign_up_response_model.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl(final AuthRemoteDataSource _remoteDataSource)
    implements AuthRepository {
  @override
  Future<Result<Session>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.signIn(
        email: email,
        password: password,
      );
      return Result.ok(session.toEntity());
    } on Failure catch (failure) {
      return Result.error(failure);
    } on Object catch (error) {
      return Result.error(GenericFailure(error));
    }
  }

  @override
  Future<Result<Session?>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _remoteDataSource.signUp(
        email: email,
        password: password,
        name: name,
      );
      return switch (response) {
        SignedUpWithSession(:final session) => Result.ok(session.toEntity()),
        SignUpNeedsConfirmation() => const Result.ok(null),
      };
    } on Failure catch (failure) {
      return Result.error(failure);
    } on Object catch (error) {
      return Result.error(GenericFailure(error));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Result.ok(null);
    } on Failure catch (failure) {
      return Result.error(failure);
    } on Object catch (error) {
      return Result.error(GenericFailure(error));
    }
  }
}
