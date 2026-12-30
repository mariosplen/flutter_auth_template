import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/error/failures.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_auth_template/features/auth/data/models/session_response_model.dart';
import 'package:flutter_auth_template/features/auth/data/models/sign_up_response_model.dart';
import 'package:flutter_auth_template/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_auth_template/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource;

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemoteDataSource;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(mockRemoteDataSource);
  });

  const tEmail = 'test@example.com';
  const tPassword = 'secret123';
  const tName = 'Test User';
  final tSessionResponseModel = SessionResponseModel(
    accessToken: 'test-access-token',
    refreshToken: 'test-refresh-token',
  );
  const tSession = Session(
    accessToken: 'test-access-token',
    refreshToken: 'test-refresh-token',
  );
  const tFailure = AuthFailure(AuthFailureType.invalidCredentials, 'cause');

  group('signIn', () {
    void setUpMockRemoteDataSourceSignIn(
      Future<SessionResponseModel> Function() call,
    ) {
      when(
        () => mockRemoteDataSource.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) => call());
    }

    test(
      '''
      GIVEN an account with this email and password
      WHEN the user signs in with the email and the password
      THEN the remote data source was asked to sign in with the same email
           and password
      AND an Ok result with the session from the response is returned''',
      () async {
        // given
        setUpMockRemoteDataSourceSignIn(() async => tSessionResponseModel);
        // when
        final result = await repository.signIn(
          email: tEmail,
          password: tPassword,
        );
        // then
        verify(
          () => mockRemoteDataSource.signIn(email: tEmail, password: tPassword),
        );
        expect(
          result,
          isA<Ok<Session>>().having((ok) => ok.value, 'value', tSession),
        );
      },
    );

    test(
      '''
      GIVEN the password is wrong
      WHEN the user signs in
      THEN an Err result with the auth failure from the remote data source
           is returned''',
      () async {
        // given
        setUpMockRemoteDataSourceSignIn(() async => throw tFailure);
        // when
        final result = await repository.signIn(
          email: tEmail,
          password: tPassword,
        );
        // then
        expect(
          result,
          isA<Err<void>>().having((e) => e.failure, 'failure', tFailure),
        );
      },
    );

    test(
      '''
      GIVEN Supabase Auth's sign in response has a shape the app does not
            expect
      WHEN the user signs in
      THEN an Err result with a generic failure is returned''',
      () async {
        // given
        const tError = FormatException('unexpected response');
        setUpMockRemoteDataSourceSignIn(() async => throw tError);
        // when
        final result = await repository.signIn(
          email: tEmail,
          password: tPassword,
        );
        // then
        expect(
          result,
          isA<Err<void>>().having(
            (e) => e.failure,
            'failure',
            const GenericFailure(tError),
          ),
        );
      },
    );
  });

  group('signUp', () {
    void setUpMockRemoteDataSourceSignUp(
      Future<SignUpResponseModel> Function() call,
    ) {
      when(
        () => mockRemoteDataSource.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) => call());
    }

    Future<Result<Session?>> signUp() =>
        repository.signUp(email: tEmail, password: tPassword, name: tName);

    test(
      '''
      GIVEN email confirmation is turned off in Supabase
      WHEN the user signs up with an email, a password and a name
      THEN the remote data source was asked to sign up with the same email,
           password and name
      AND an Ok result with the session from the response is returned''',
      () async {
        // given
        setUpMockRemoteDataSourceSignUp(
          () async => SignedUpWithSession(tSessionResponseModel),
        );
        // when
        final result = await signUp();
        // then
        verify(
          () => mockRemoteDataSource.signUp(
            email: tEmail,
            password: tPassword,
            name: tName,
          ),
        );
        expect(
          result,
          isA<Ok<Session?>>().having((ok) => ok.value, 'value', tSession),
        );
      },
    );

    test(
      '''
      GIVEN email confirmation is turned on in Supabase
      WHEN the user signs up
      THEN an Ok result without a session is returned''',
      () async {
        // given
        setUpMockRemoteDataSourceSignUp(
          () async => const SignUpNeedsConfirmation(),
        );
        // when
        final result = await signUp();
        // then
        expect(
          result,
          isA<Ok<Session?>>().having((ok) => ok.value, 'value', isNull),
        );
      },
    );

    test(
      '''
      GIVEN there is already an account with this email address
      WHEN the user signs up
      THEN an Err result with the auth failure from the remote data source
           is returned''',
      () async {
        // given
        setUpMockRemoteDataSourceSignUp(() async => throw tFailure);
        // when
        final result = await signUp();
        // then
        expect(
          result,
          isA<Err<Session?>>().having((e) => e.failure, 'failure', tFailure),
        );
      },
    );

    test(
      '''
      GIVEN Supabase Auth's sign up response has a shape the app does not
            expect
      WHEN the user signs up
      THEN an Err result with a generic failure is returned''',
      () async {
        // given
        const tError = FormatException('unexpected response');
        setUpMockRemoteDataSourceSignUp(() async => throw tError);
        // when
        final result = await signUp();
        // then
        expect(
          result,
          isA<Err<Session?>>().having(
            (e) => e.failure,
            'failure',
            const GenericFailure(tError),
          ),
        );
      },
    );
  });

  group('signOut', () {
    test(
      '''
      GIVEN a signed in user
      WHEN the user signs out
      THEN the remote data source was asked to sign out
      AND an Ok result is returned''',
      () async {
        // given
        when(() => mockRemoteDataSource.signOut()).thenAnswer((_) async {});
        // when
        final result = await repository.signOut();
        // then
        verify(() => mockRemoteDataSource.signOut()).called(1);
        expect(result, isA<Ok<void>>());
      },
    );

    test(
      '''
      GIVEN the device is offline
      WHEN the user signs out
      THEN an Err result with the failure from the remote data source is
           returned''',
      () async {
        // given
        const tOffline = NetworkFailure('offline');
        when(() => mockRemoteDataSource.signOut())
            .thenAnswer((_) async => throw tOffline);
        // when
        final result = await repository.signOut();
        // then
        expect(
          result,
          isA<Err<void>>().having((e) => e.failure, 'failure', tOffline),
        );
      },
    );

    test(
      '''
      GIVEN signing out fails with an unexpected error
      WHEN the user signs out
      THEN an Err result with a generic failure is returned''',
      () async {
        // given
        const tError = FormatException('unexpected response');
        when(() => mockRemoteDataSource.signOut())
            .thenAnswer((_) async => throw tError);
        // when
        final result = await repository.signOut();
        // then
        expect(
          result,
          isA<Err<void>>().having(
            (e) => e.failure,
            'failure',
            const GenericFailure(tError),
          ),
        );
      },
    );
  });
}
