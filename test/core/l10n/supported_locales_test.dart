import 'dart:io';

import 'package:flutter_auth_template/core/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final languages = {
    for (final locale in AppLocalizations.supportedLocales) locale.toString(),
  };

  Set<String> matches(String source, String pattern) => {
    for (final match in RegExp(pattern).allMatches(source)) match[1]!,
  };

  group('per-app language settings', () {
    test(
      '''
      GIVEN the languages the app is translated to
      WHEN the Android locale config is read
      THEN it lists exactly those languages''',
      () {
        // when
        final config = File('android/app/src/main/res/xml/locales_config.xml')
            .readAsStringSync();
        // then
        expect(matches(config, 'android:name="([^"]+)"'), languages);
      },
    );

    test(
      '''
      GIVEN the languages the app is translated to
      WHEN the iOS Info.plist is read
      THEN it lists exactly those languages''',
      () {
        // when
        final plist = File('ios/Runner/Info.plist').readAsStringSync();
        final array = RegExp(
          r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
          dotAll: true,
        ).firstMatch(plist)![1]!;
        // then
        expect(matches(array, '<string>([^<]+)</string>'), languages);
      },
    );
  });
}
