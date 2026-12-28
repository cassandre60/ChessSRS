import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/board_editor/board_editor_controller.dart';
import 'package:chess_srs/src/view/board_editor/board_editor_filters.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('BoardEditorFilters', () {
    testWidgets('shows side to move and castling rows in king-then-queen order', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: BoardEditorFilters(params: null)),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('White to play'), findsOneWidget);
      expect(find.text('Black to play'), findsOneWidget);

      // King wing is listed before queen wing for each side (UI convention).
      final whiteKing = tester.getTopLeft(find.text('White O-O'));
      final whiteQueen = tester.getTopLeft(find.text('White O-O-O'));
      final blackKing = tester.getTopLeft(find.text('Black O-O'));
      final blackQueen = tester.getTopLeft(find.text('Black O-O-O'));

      expect(whiteKing.dy, lessThan(whiteQueen.dy));
      expect(blackKing.dy, lessThan(blackQueen.dy));
    });

    testWidgets('tapping side to play updates the controller state', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: BoardEditorFilters(params: null)),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(BoardEditorFilters)));
      expect(container.read(boardEditorControllerProvider(null)).sideToPlay, Side.white);

      await tester.tap(find.text('Black to play'));
      await tester.pumpAndSettle();

      expect(container.read(boardEditorControllerProvider(null)).sideToPlay, Side.black);
    });

    testWidgets('impossible castling wing is visible but disabled', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: BoardEditorFilters(params: null)),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(BoardEditorFilters)));
      // Remove white king rook: white O-O is no longer possible, white O-O-O remains.
      container
          .read(boardEditorControllerProvider(null).notifier)
          .loadFen('r3k2r/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBN1 w Qkq - 0 1');
      await tester.pumpAndSettle();

      expect(find.text('White O-O'), findsOneWidget);
      expect(find.text('White O-O-O'), findsOneWidget);

      SrsSwitch switchFor(String label) {
        return tester.widget<SrsSwitch>(
          find.descendant(
            of: find.ancestor(of: find.text(label), matching: find.byType(SrsSettingsRow)),
            matching: find.byType(SrsSwitch),
          ),
        );
      }

      expect(switchFor('White O-O').onChanged, isNull);
      expect(switchFor('White O-O-O').onChanged, isNotNull);
    });
  });
}
