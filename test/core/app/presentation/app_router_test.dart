import 'package:flutter/widgets.dart';
import 'package:flutter_auth_template/core/app/presentation/app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockBuildContext extends Mock implements BuildContext;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GoRouter buildRouter({required bool isSignedIn}) {
    final router = createRouter(isSignedIn: () => isSignedIn);
    addTearDown(router.dispose);
    return router;
  }

  Future<String?> redirect(GoRouter router, String location) async =>
      await router.configuration.topRedirect(
        MockBuildContext(),
        GoRouterState(
          router.configuration,
          uri: Uri.parse(location),
          matchedLocation: location,
          fullPath: location,
          pathParameters: const {},
          pageKey: const ValueKey('page'),
        ),
      );

  group('redirect', () {
    test(
      '''
      GIVEN a signed out user
      WHEN they open a screen inside the app
      THEN they are sent to the sign-in screen''',
      () async {
        // given
        final router = buildRouter(isSignedIn: false);
        // when
        final result = await redirect(router, '/posts/new');
        // then
        expect(result, '/sign-in');
      },
    );

    test(
      '''
      GIVEN a signed out user
      WHEN they open the sign-up screen
      THEN they stay there''',
      () async {
        // given
        final router = buildRouter(isSignedIn: false);
        // when
        final result = await redirect(router, '/sign-in/sign-up');
        // then
        expect(result, isNull);
      },
    );

    test(
      '''
      GIVEN a signed in user
      WHEN they are on the sign-up screen, like right after signing up
      THEN they are sent to the posts''',
      () async {
        // given
        final router = buildRouter(isSignedIn: true);
        // when
        final result = await redirect(router, '/sign-in/sign-up');
        // then
        expect(result, '/posts');
      },
    );

    test(
      '''
      GIVEN a signed in user
      WHEN they open a screen inside the app
      THEN they stay there''',
      () async {
        // given
        final router = buildRouter(isSignedIn: true);
        // when
        final result = await redirect(router, '/profile');
        // then
        expect(result, isNull);
      },
    );
  });
}
