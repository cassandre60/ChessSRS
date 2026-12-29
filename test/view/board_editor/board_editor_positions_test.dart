import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/board_editor/position.dart';
import 'package:chess_srs/src/view/board_editor/board_editor_positions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('BoardEditorPositionsScreen', () {
    testWidgets('loads openings and invokes callback on selection', (tester) async {
      Position? selected;
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: BoardEditorPositionsScreen(onPositionSelected: (position) => selected = position),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SrsPageHead), findsOneWidget);
      expect(find.byType(SrsSettingsRow), findsWidgets);
      expect(find.text("King's Pawn"), findsOneWidget);

      await tester.tap(find.text("King's Pawn"));
      await tester.pump();

      expect(selected, isNotNull);
      expect(selected!.name, "King's Pawn");
      expect(selected!.fen, isNotEmpty);
    });

    testWidgets('switching to endgames shows endgame positions', (tester) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: BoardEditorPositionsScreen(onPositionSelected: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mate Queen and Rook'), findsNothing);

      // Switch to the endgames tab via the segmented control.
      await tester.tap(find.text('Endgame positions'));
      await tester.pumpAndSettle();

      expect(find.text('Mate Queen and Rook'), findsOneWidget);
    });
  });
}
