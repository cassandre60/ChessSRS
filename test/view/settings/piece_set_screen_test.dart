import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/view/settings/piece_set_screen.dart';
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_provider_scope.dart';

/// No SPEC invariant names the piece-set picker (it is a settings UI), so
/// these tests pin the curated-set contract stated in the screen itself.
void main() {
  group('PieceSetScreen', () {
    testWidgets('shows only the curated piece sets', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const PieceSetScreen());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      for (final set in const [
        PieceSet.cburnett,
        PieceSet.merida,
        PieceSet.pirouetti,
        PieceSet.alpha,
        PieceSet.mpchess,
      ]) {
        expect(find.text(set.label), findsOneWidget);
      }

      // Non-curated sets must not appear in the picker.
      expect(find.text(PieceSet.staunty.label), findsNothing);
      expect(find.text(PieceSet.horsey.label), findsNothing);
    });

    testWidgets('marks the default piece set as selected', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const PieceSetScreen());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      bool isSelected(PieceSet set) {
        final row = tester.widget<SrsSettingsRow>(
          find.ancestor(of: find.text(set.label), matching: find.byType(SrsSettingsRow)),
        );
        return row.selected ?? false;
      }

      // Default piece set is cburnett, which is curated and therefore selected.
      expect(isSelected(PieceSet.cburnett), isTrue);
      expect(isSelected(PieceSet.merida), isFalse);
      expect(isSelected(PieceSet.pirouetti), isFalse);
      expect(isSelected(PieceSet.alpha), isFalse);
      expect(isSelected(PieceSet.mpchess), isFalse);
    });
  });
}
