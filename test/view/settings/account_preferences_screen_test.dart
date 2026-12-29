import 'package:chess_srs/src/model/account/account_preferences.dart';
import 'package:chess_srs/src/model/account/account_repository.dart';
import 'package:chess_srs/src/model/auth/auth_controller.dart';
import 'package:chess_srs/src/view/settings/account_preferences_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('AccountPreferencesScreen', () {
    testWidgets('shows sign-in prompt when logged out', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AccountPreferencesScreen(),
        overrides: {
          authControllerProvider: authControllerProvider.overrideWith(_SignedOut.new),
          accountPreferencesProvider: accountPreferencesProvider.overrideWith(
            _FakeAccountPreferences.new,
          ),
          kidModeProvider: kidModeProvider.overrideWith((ref) => Future.value(false)),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('You must be logged in to view this page.'), findsOneWidget);
      expect(find.text('Display'), findsNothing);
      expect(find.text('Privacy'), findsNothing);
    });
  });
}

class _SignedOut extends AuthController {
  @override
  AuthUser? build() => null;
}

class _FakeAccountPreferences extends AccountPreferences {
  @override
  Future<AccountPrefState> build() => Future.value(defaultAccountPreferences);
}
