import 'package:chess_srs/src/constants.dart';
import 'package:chess_srs/src/widgets/board_preview.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of SmallBoardPreview
/// (SPEC.md has no INV-xxx for board preview rendering or interaction), so each
/// test below states the contract it pins instead of citing an unrelated
/// invariant id.
void main() {
  group('SmallBoardPreview', () {
    testWidgets('renders a static board and the description', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: SmallBoardPreview(
            orientation: Side.black,
            fen: kInitialFEN,
            description: Text('A position'),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(StaticChessboard), findsOneWidget);
      final board = tester.widget<StaticChessboard>(find.byType(StaticChessboard));
      expect(board.fen, kInitialFEN);
      expect(board.orientation, Side.black);
      expect(find.text('A position'), findsOneWidget);
    });

    testWidgets('loading constructor shows a placeholder without a board', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: SmallBoardPreview.loading()),
      );
      await tester.pumpWidget(app);

      expect(find.byType(StaticChessboard), findsNothing);
      // Placeholder renders board-sized and description-sized black containers.
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('invokes onTap when the preview is tapped', (WidgetTester tester) async {
      var tapped = false;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: SmallBoardPreview(
            orientation: Side.white,
            fen: kInitialFEN,
            description: const Text('Tap me'),
            onTap: () {
              tapped = true;
            },
          ),
        ),
      );
      await tester.pumpWidget(app);

      await tester.tap(find.text('Tap me'));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
