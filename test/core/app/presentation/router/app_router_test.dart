import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:flutter_auth_template/core/app/presentation/router/app_router.dart';
import 'package:flutter_auth_template/core/app/presentation/screen/app_tabs.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/core/l10n/app_localizations.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_in_screen.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_up_screen.dart';
import 'package:flutter_auth_template/features/posts/domain/repositories/posts_repository.dart';
import 'package:flutter_auth_template/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/create_post_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/posts_screen.dart';
import 'package:flutter_auth_template/features/profile/domain/entities/profile.dart';
import 'package:flutter_auth_template/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_auth_template/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter_auth_template/features/settings/presentation/screen/settings_screen.dart';
import 'package:flutter_auth_template/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppCubit extends MockCubit<AppState> implements AppCubit;

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit;

class _MockPostsRepository extends Mock implements PostsRepository;

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  group('createRouter', () {
    late _MockAppCubit mockAppCubit;
    late _MockAuthCubit mockAuthCubit;
    late GoRouter router;

    setUp(() {
      mockAppCubit = _MockAppCubit();
      mockAuthCubit = _MockAuthCubit();
      when(() => mockAuthCubit.state).thenReturn(const AuthState());

      final mockPostsRepository = _MockPostsRepository();
      when(mockPostsRepository.getPosts)
          .thenAnswer((_) async => const Result.ok([]));
      final mockProfileRepository = _MockProfileRepository();
      when(mockProfileRepository.getProfile).thenAnswer(
        (_) async => Result.ok(
          Profile(
            id: '5f1c2a34-9d1e-4b7a-8c55-0a1b2c3d4e5f',
            name: 'Test User',
            email: 'test@example.com',
            createdAt: DateTime.utc(2026, 1, 1, 10),
          ),
        ),
      );
      sl
        ..registerFactory(() => PostsCubit(mockPostsRepository))
        ..registerFactory(() => ProfileCubit(mockProfileRepository));

      router = createRouter(mockAppCubit);
    });

    tearDown(() async {
      router.dispose();
      await sl.reset();
    });

    void setUpMockSignedIn({required bool isSignedIn}) {
      when(() => mockAppCubit.state)
          .thenReturn(AppState(isSignedIn: isSignedIn));
    }

    Future<void> pumpRouter(WidgetTester tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AppCubit>.value(value: mockAppCubit),
            BlocProvider<AuthCubit>.value(value: mockAuthCubit),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      '''
      GIVEN a signed out user
      WHEN the app opens
      THEN the sign in screen is shown''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: false);
        // when
        await pumpRouter(tester);
        // then
        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      '''
      GIVEN a signed out user
      WHEN the user opens the sign up screen and goes back
      THEN the sign in screen is shown again''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: false);
        await pumpRouter(tester);
        // when
        await tester.tap(find.byType(TextButton));
        await tester.pumpAndSettle();
        expect(find.byType(SignUpScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        // then
        expect(find.byType(SignUpScreen), findsNothing);
        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      '''
      GIVEN a signed in user
      WHEN the app opens
      THEN the posts tab is shown''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: true);
        // when
        await pumpRouter(tester);
        // then
        expect(find.byType(AppTabs), findsOneWidget);
        expect(find.byType(PostsScreen), findsOneWidget);
      },
    );

    testWidgets(
      '''
      GIVEN a signed in user
      WHEN the user taps the settings tab
      THEN the settings are shown''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: true);
        await pumpRouter(tester);
        // when
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pumpAndSettle();
        // then
        expect(find.byType(SettingsScreen), findsOneWidget);
      },
    );

    testWidgets(
      '''
      GIVEN a signed in user on the posts tab
      WHEN the user opens the create post screen and goes back
      THEN it opened over the tabs
      AND the posts tab is shown again''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: true);
        await pumpRouter(tester);
        // when
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.byType(CreatePostScreen), findsOneWidget);
        expect(find.byType(BottomNavigationBar), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
        // then
        expect(find.byType(CreatePostScreen), findsNothing);
        expect(find.byType(PostsScreen), findsOneWidget);
      },
    );

    testWidgets(
      '''
      GIVEN a signed in user on the create post screen
      WHEN the session expires and the router is refreshed
      THEN only the sign in screen is shown''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: true);
        await pumpRouter(tester);
        router.go(const CreatePostRoute().location);
        await tester.pumpAndSettle();
        // when
        setUpMockSignedIn(isSignedIn: false);
        router.refresh();
        await tester.pumpAndSettle();
        // then
        expect(find.byType(SignInScreen), findsOneWidget);
        expect(find.byType(CreatePostScreen), findsNothing);
        expect(find.byType(AppTabs), findsNothing);
      },
    );

    testWidgets(
      '''
      GIVEN a signed in user
      WHEN an unknown link is opened
      THEN the posts tab is shown''',
      (tester) async {
        // given
        setUpMockSignedIn(isSignedIn: true);
        await pumpRouter(tester);
        // when
        router.go('/unknown');
        await tester.pumpAndSettle();
        // then
        expect(find.byType(PostsScreen), findsOneWidget);
      },
    );
  });
}
