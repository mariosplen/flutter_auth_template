import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/domain/entities/sign_up_result.dart';
import 'package:flutter_auth_template/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_auth_template/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockSessionRepository extends Mock implements SessionRepository;

void main() {
  late SignUpUseCase usecase;
  late MockAuthRepository mockAuthRepository;
  late MockSessionRepository mockSessionRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockSessionRepository = MockSessionRepository();
    usecase = SignUpUseCase(
      authRepository: mockAuthRepository,
      sessionRepository: mockSessionRepository,
    );
  });

  const tEmail = 'test@example.com';
  const tPassword = 'secret123';
  const tName = 'Test User';
  const tSession = Session(
    accessToken: 'test-access-token',
    refreshToken: 'test-refresh-token',
  );
  const tFailure = AuthFailure(.invalidCredentials, 'cause');

  void setUpMockSignUp(Result<Session?> result) {
    when(
      () => mockAuthRepository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async => result);
  }

  Future<Result<SignUpResult>> signUp() =>
      usecase(email: tEmail, password: tPassword, name: tName);

  test(
    '''
    GIVEN email confirmation is turned off in Supabase
    WHEN the sign up use case is called with an email, a password and a name
    THEN the auth repository was asked to sign up with the same email,
         password and name
    AND the session is saved, so the user is signed in
    AND an Ok result with signed up is returned''',
    () async {
      // given
      setUpMockSignUp(const Result.ok(tSession));
      when(() => mockSessionRepository.save(tSession)).thenAnswer((_) async {});
      // when
      final result = await signUp();
      // then
      verify(
        () => mockAuthRepository.signUp(
          email: tEmail,
          password: tPassword,
          name: tName,
        ),
      ).called(1);
      verify(() => mockSessionRepository.save(tSession)).called(1);
      expect(
        result,
        isA<Ok<SignUpResult>>().having(
          (ok) => ok.value,
          'value',
          isA<SignedUp>(),
        ),
      );
    },
  );

  test(
    '''
    GIVEN email confirmation is turned on in Supabase
    WHEN the sign up use case is called
    THEN no session is saved, because there is none yet
    AND an Ok result with confirmation required is returned''',
    () async {
      // given
      setUpMockSignUp(const Result.ok(null));
      // when
      final result = await signUp();
      // then
      verifyZeroInteractions(mockSessionRepository);
      expect(
        result,
        isA<Ok<SignUpResult>>().having(
          (ok) => ok.value,
          'value',
          isA<ConfirmationRequired>(),
        ),
      );
    },
  );

  test(
    '''
    GIVEN there is already an account with this email address
    WHEN the sign up use case is called
    THEN no session is saved
    AND an Err result with the failure from the auth repository is
        returned''',
    () async {
      // given
      setUpMockSignUp(const Result.error(tFailure));
      // when
      final result = await signUp();
      // then
      verifyZeroInteractions(mockSessionRepository);
      expect(
        result,
        isA<Err<SignUpResult>>().having((e) => e.failure, 'failure', tFailure),
      );
    },
  );
}
