import 'package:flutter/services.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/failures.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_auth_template/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockSessionRepository extends Mock implements SessionRepository;

void main() {
  late SignOutUseCase usecase;
  late MockAuthRepository mockAuthRepository;
  late MockSessionRepository mockSessionRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockSessionRepository = MockSessionRepository();
    usecase = SignOutUseCase(
      authRepository: mockAuthRepository,
      sessionRepository: mockSessionRepository,
    );
  });

  void setUpMockSignOut(Result<void> result) {
    when(() => mockAuthRepository.signOut()).thenAnswer((_) async => result);
  }

  test(
    '''
    GIVEN a signed in user
    WHEN the sign out use case is called
    THEN the auth repository was asked to sign out
    AND the session is cleared after that, because the request needs its
        access token''',
    () async {
      // given
      setUpMockSignOut(const Result.ok(null));
      when(() => mockSessionRepository.clear()).thenAnswer((_) async {});
      // when
      await usecase();
      // then
      verifyInOrder([
        () => mockAuthRepository.signOut(),
        () => mockSessionRepository.clear(),
      ]);
    },
  );

  test(
    '''
    GIVEN a signed in user
    AND the device is offline
    WHEN the sign out use case is called
    THEN the session is still cleared, so the user is signed out locally''',
    () async {
      // given
      setUpMockSignOut(const Result.error(NetworkFailure('offline')));
      when(() => mockSessionRepository.clear()).thenAnswer((_) async {});
      // when
      await usecase();
      // then
      verify(() => mockSessionRepository.clear()).called(1);
    },
  );

  test(
    '''
    GIVEN a signed in user
    AND secure storage is unavailable
    WHEN the sign out use case is called
    THEN it completes without throwing, because the session in memory is
         already cleared''',
    () async {
      // given
      setUpMockSignOut(const Result.ok(null));
      when(
        () => mockSessionRepository.clear(),
      ).thenAnswer((_) async => throw PlatformException(code: 'unavailable'));
      // when
      final result = usecase();
      // then
      await expectLater(result, completes);
    },
  );
}
