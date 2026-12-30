import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fromJson', () {
    test(
      '''
      GIVEN the JSON of an app state that also has a signed in flag
      WHEN it is parsed into an app state
      THEN only the theme mode is read
      AND the user is signed out, as the default''',
      () {
        // given
        final jsonMap = <String, dynamic>{
          'themeMode': 'light',
          'isSignedIn': true,
        };
        // when
        final result = AppState.fromJson(jsonMap);
        // then
        expect(result, const AppState(themeMode: .light));
      },
    );
  });

  group('toJson', () {
    test(
      '''
      GIVEN a signed in user with the dark theme mode
      WHEN the app state is converted to JSON, so it can be saved
      THEN the JSON map only has the theme mode''',
      () {
        // given
        const tAppState = AppState(themeMode: .dark, isSignedIn: true);
        // when
        final result = tAppState.toJson();
        // then
        expect(result, {'themeMode': 'dark'});
      },
    );
  });
}
