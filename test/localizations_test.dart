import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/localizations.dart';
import 'package:chess_srs/src/model/settings/general_preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'binding.dart';
import 'test_container.dart';

class _FakeGeneralPreferencesNotifier extends GeneralPreferencesNotifier {
  _FakeGeneralPreferencesNotifier(this._initialState);
  final GeneralPrefs _initialState;

  @override
  GeneralPrefs build() => _initialState;
}

void main() {
  TestLichessBinding.ensureInitialized();

  group('localizationsProvider', () {
    test('uses explicit locale from preferences', () async {
      final container = await makeContainer(
        overrides: {
          generalPreferencesProvider: generalPreferencesProvider.overrideWith(
            () => _FakeGeneralPreferencesNotifier(
              GeneralPrefs.defaults.copyWith(locale: const Locale('fr')),
            ),
          ),
        },
      );
      addTearDown(container.dispose);

      final active = container.read(localizationsProvider);

      expect(active.locale, const Locale('fr'));
      expect(active.strings, isA<AppLocalizations>());
      expect(active.strings.localeName, 'fr');
    });

    test('falls back to system locale when preference is null', () async {
      final binding = TestWidgetsFlutterBinding.instance;
      binding.platformDispatcher.localeTestValue = const Locale('es');
      addTearDown(binding.platformDispatcher.clearLocaleTestValue);

      final container = await makeContainer(
        overrides: {
          generalPreferencesProvider: generalPreferencesProvider.overrideWith(
            () => _FakeGeneralPreferencesNotifier(GeneralPrefs.defaults),
          ),
        },
      );
      addTearDown(container.dispose);

      final active = container.read(localizationsProvider);

      expect(active.locale, const Locale('es'));
      expect(active.strings.localeName, 'es');
    });
  });
}
