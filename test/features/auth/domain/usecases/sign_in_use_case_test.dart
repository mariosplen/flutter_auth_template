import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_auth_template/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockSessionRepository extends Mock implements SessionRepository;

void main() {
  late SignInUseCase usecase;
  late MockAuthRepository mockAuthRepository;
  late MockSessionRepository mockSessionRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockSessionRepository = MockSessionRepository();
    usecase = SignInUseCase(
      authRepository: mockAuthRepository,
      sessionRepository: mockSessionRepository,
    );
  });

  const tEmail = 'test@example.com';
  const tPassword = 'secret123';
  const tSession = Session(
    accessToken: 'test-access-token',
    refreshToken: 'test-refresh-token',
  );
  const tFailure = AuthFailure(.invalidCredentials, 'cause');

  void setUpMockSignIn(Result<Session> result) {
    when(
      () => mockAuthRepository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => result);
  }

  test(
    '''
    GIVEN an account with this email and password
    WHEN the sign in use case is called with the email and the password
    THEN the auth repository was asked to sign in with the same email and
         password
    AND the session is saved, so the user is signed in
    AND an Ok result is returned''',
    () async {
      // given
      setUpMockSignIn(const Result.ok(tSession));
      when(() => mockSessionRepository.save(tSession)).thenAnswer((_) async {});
      // when
      final result = await usecase(email: tEmail, password: tPassword);
      // then
      verify(
        () => mockAuthRepository.signIn(email: tEmail, password: tPassword),
      ).called(1);
      verify(() => mockSessionRepository.save(tSession)).called(1);
      expect(result, isA<Ok<void>>());
    },
  );

  test(
    '''
    GIVEN the password is wrong
    WHEN the sign in use case is called
    THEN no session is saved, so the user stays signed out
    AND an Err result with the failure from the auth repository is
        returned''',
    () async {
      // given
      setUpMockSignIn(const Result.error(tFailure));
      // when
      final result = await usecase(email: tEmail, password: tPassword);
      // then
      verifyZeroInteractions(mockSessionRepository);
      expect(
        result,
        isA<Err<void>>().having((e) => e.failure, 'failure', tFailure),
      );
    },
  );
}
