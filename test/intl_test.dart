import 'dart:convert';
import 'dart:ui';

import 'package:chess_srs/src/intl.dart';
import 'package:chess_srs/src/model/settings/general_preferences.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'binding.dart';

void main() {
  TestLichessBinding.ensureInitialized();
  final binding = TestLichessBinding.instance;
  final widgetsBinding = TestWidgetsFlutterBinding.instance;

  tearDown(() async {
    await binding.sharedPreferences.clear();
    widgetsBinding.platformDispatcher.clearLocaleTestValue();
    Intl.defaultLocale = null;
  });

  group('getSystemLocale', () {
    test('returns system locale when supported', () {
      widgetsBinding.platformDispatcher.localeTestValue = const Locale('en', 'US');

      final locale = getSystemLocale(widgetsBinding);

      expect(locale, const Locale('en', 'US'));
    });

    test('falls back to en when system locale is unsupported', () {
      widgetsBinding.platformDispatcher.localeTestValue = const Locale('xx');

      final locale = getSystemLocale(widgetsBinding);

      expect(locale, const Locale('en'));
    });
  });

  group('setupIntl', () {
    test('uses system locale and sets Intl.defaultLocale when no pref stored', () async {
      widgetsBinding.platformDispatcher.localeTestValue = const Locale('en', 'US');

      final locale = await Future(() => setupIntl(widgetsBinding));

      expect(locale, const Locale('en', 'US'));
      expect(Intl.defaultLocale, 'en-US');
    });

    test('uses stored locale preference over system locale', () async {
      widgetsBinding.platformDispatcher.localeTestValue = const Locale('en', 'US');
      final prefs = GeneralPrefs.defaults.copyWith(locale: const Locale('fr'));
      await binding.sharedPreferences.setString(
        PrefCategory.general.storageKey,
        jsonEncode(prefs.toJson()),
      );

      final locale = await Future(() => setupIntl(widgetsBinding));

      expect(locale, const Locale('fr'));
      expect(Intl.defaultLocale, 'fr');
    });

    test('falls back to system locale when stored pref has null locale', () async {
      widgetsBinding.platformDispatcher.localeTestValue = const Locale('en', 'US');
      await binding.sharedPreferences.setString(
        PrefCategory.general.storageKey,
        jsonEncode(GeneralPrefs.defaults.toJson()),
      );

      final locale = await Future(() => setupIntl(widgetsBinding));

      expect(locale, const Locale('en', 'US'));
      expect(Intl.defaultLocale, 'en-US');
    });
  });
}
