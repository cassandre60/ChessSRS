import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/settings/board_preferences.dart';
import 'package:chess_srs/src/widgets/board.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_provider_scope.dart';

void main() {
  group('BoardWidget', () {
    ChessboardController makeController() {
      return ChessboardController(
        game: buildGameData(
          fen: kInitialFEN,
          variant: Variant.standard,
          position: Chess.initial,
          playerSide: PlayerSide.white,
          castlingMethod: CastlingMethod.kingTwoSquares,
          boardHighlights: true,
        ),
      );
    }

    testWidgets('renders a chessboard', (tester) async {
      final controller = makeController();
      addTearDown(controller.dispose);

      final settings = BoardPrefs.defaults.toBoardSettings(Variant.standard);

      final app = await makeTestProviderScopeApp(
        tester,
        home: BoardWidget(
          size: 300,
          orientation: Side.white,
          settings: settings,
          controller: controller,
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(Chessboard), findsOneWidget);
    });

    testWidgets('shows error overlay when error is provided', (tester) async {
      final controller = makeController();
      addTearDown(controller.dispose);

      final settings = BoardPrefs.defaults.toBoardSettings(Variant.standard);

      final app = await makeTestProviderScopeApp(
        tester,
        home: BoardWidget(
          size: 300,
          orientation: Side.white,
          settings: settings,
          controller: controller,
          error: 'Invalid position',
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Invalid position'), findsOneWidget);
    });
  });
}
