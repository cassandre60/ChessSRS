import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/view/explorer/opening_explorer_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

/// Widget coverage for [OpeningExplorerSettings], the opening explorer's database
/// settings sheet. Covers the default (master) branch and the database selector.
void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(tester, home: const Scaffold(body: OpeningExplorerSettings())),
    );
    await tester.pumpAndSettle();
  }

  group('OpeningExplorerSettings', () {
    testWidgets('shows master database options and timespan by default', (tester) async {
      await open(tester);

      // Database selector exposes the four supported databases.
      expect(find.text('Masters'), findsOneWidget);
      expect(find.text('Lichess'), findsOneWidget);
      expect(find.text('Player'), findsOneWidget);
      expect(find.text('ChessDB'), findsOneWidget);

      // Master is the default db, so the master timespan control is shown.
      expect(find.text('Timespan'), findsOneWidget);
      expect(find.text('All time'), findsOneWidget);

      // Rows are rendered as Diagram settings rows.
      expect(find.byType(SrsSettingsRow), findsWidgets);
    });
  });
}
