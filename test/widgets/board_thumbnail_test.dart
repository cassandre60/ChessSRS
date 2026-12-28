import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chess_srs/src/constants.dart';
import 'package:chess_srs/src/widgets/board_thumbnail.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of BoardThumbnail
/// (SPEC.md has no INV-xxx for board thumbnail rendering or interaction), so
/// each test below states the contract it pins instead of citing an unrelated
/// invariant id.
void main() {
  group('BoardThumbnail', () {
    testWidgets('renders a static board for a position', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: BoardThumbnail(size: 100, orientation: Side.white, fen: kInitialFEN),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(StaticChessboard), findsOneWidget);
      expect(tester.widget<StaticChessboard>(find.byType(StaticChessboard)).fen, kInitialFEN);
      expect(
        tester.widget<StaticChessboard>(find.byType(StaticChessboard)).orientation,
        Side.white,
      );
    });

    testWidgets('loading constructor renders a board without tap handling', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: BoardThumbnail.loading(size: 100)),
      );
      await tester.pumpWidget(app);

      expect(find.byType(StaticChessboard), findsOneWidget);
      expect(find.byType(GestureDetector), findsNothing);
      expect(
        tester.widget<StaticChessboard>(find.byType(StaticChessboard)).orientation,
        Side.white,
      );
    });

    testWidgets('shows header and footer when provided', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: BoardThumbnail(
            size: 100,
            orientation: Side.white,
            fen: kInitialFEN,
            header: Text('Header'),
            footer: Text('Footer'),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('wraps the board in a tap target when onTap is provided', (
      WidgetTester tester,
    ) async {
      var tapped = false;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: BoardThumbnail(
            size: 100,
            orientation: Side.white,
            fen: kInitialFEN,
            onTap: () {
              tapped = true;
            },
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(GestureDetector), findsOneWidget);
      expect(find.byType(AnimatedScale), findsOneWidget);

      await tester.tap(find.byType(GestureDetector));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('shows an evaluation gauge when enabled with winning chances', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: BoardThumbnail(
            size: 100,
            orientation: Side.white,
            fen: kInitialFEN,
            showEvaluationGauge: true,
            whiteWinningChances: 0.6,
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(StaticChessboard), findsOneWidget);
      // The gauge renders a Row (board + gauge) inside a DecoratedBox; the
      // placeholder grey container is not used when winning chances are given.
      expect(find.byType(Row), findsWidgets);
      expect(find.byType(ClipRRect), findsOneWidget);
    });
  });
}
