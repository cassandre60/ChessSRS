import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/utils/l10n_context.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<BuildContext> pumpLocalizedContext(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );
    return tester.element(find.byType(Scaffold));
  }

  testWidgets('context.l10n returns the localized AppLocalizations', (tester) async {
    final context = await pumpLocalizedContext(tester);

    final l10n = context.l10n;

    expect(l10n, isA<AppLocalizations>());
    expect(l10n, same(AppLocalizations.of(context)));
    expect(l10n.playingRightNow, AppLocalizations.of(context).playingRightNow);
  });
}
