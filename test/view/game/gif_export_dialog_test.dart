import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/view/game/gif_export_dialog.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

/// No SPEC invariant names the GIF export options UI contract (SPEC.md has no
/// INV-xxx for export toggles), so each test states the contract it pins
/// instead of citing an unrelated invariant id.
void main() {
  group('GifExport', () {
    testWidgets('renders export options with expected defaults', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GifExport(gameId: GameId('abcdefgh'), orientation: Side.white),
      );
      await tester.pumpWidget(app);

      expect(find.text('GIF Export Options'), findsOneWidget);
      expect(find.text('Player names'), findsOneWidget);
      expect(find.text('Move annotations'), findsOneWidget);
      expect(find.text('Chess clock'), findsOneWidget);

      // Defaults: player names and ratings on, annotations and clock off.
      Switch switchFor(String label) {
        final tile = find.ancestor(of: find.text(label), matching: find.byType(ListTile));
        return tester.widget<Switch>(find.descendant(of: tile, matching: find.byType(Switch)));
      }

      expect(switchFor('Player names').value, isTrue);
      expect(switchFor('Move annotations').value, isFalse);
      expect(switchFor('Chess clock').value, isFalse);
    });

    testWidgets('toggling a switch updates its value', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GifExport(gameId: GameId('abcdefgh'), orientation: Side.white),
      );
      await tester.pumpWidget(app);

      Finder switchFinder(String label) {
        final tile = find.ancestor(of: find.text(label), matching: find.byType(ListTile));
        return find.descendant(of: tile, matching: find.byType(Switch));
      }

      expect(tester.widget<Switch>(switchFinder('Move annotations')).value, isFalse);

      await tester.tap(switchFinder('Move annotations'));
      await tester.pump();

      expect(tester.widget<Switch>(switchFinder('Move annotations')).value, isTrue);
    });
  });
}
