import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/model/account/account_repository.dart';
import 'package:chess_srs/src/view/account/account_menu.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('AccountMenuScreen', () {
    testWidgets('shows sign-in button when there is no signed-in user', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AccountMenuScreen(),
        overrides: {accountProvider: accountProvider.overrideWith((ref) => Future.value(null))},
      );

      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump();

      final context = tester.element(find.byType(AccountMenuScreen));
      final l10n = AppLocalizations.of(context);

      expect(find.text(l10n.mobileAccount), findsOneWidget);
      expect(find.text(l10n.signIn), findsOneWidget);
      expect(find.text(l10n.logOut), findsNothing);
    });
  });
}
