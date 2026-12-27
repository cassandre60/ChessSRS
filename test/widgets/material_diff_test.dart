import 'package:chess_srs/src/model/game/material_diff.dart';
import 'package:chess_srs/src/model/settings/board_preferences.dart';
import 'package:chess_srs/src/styles/lichess_icons.dart';
import 'package:chess_srs/src/widgets/material_diff.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  group('MaterialDifferenceDisplay', () {
    testWidgets('renders nothing when material difference format is hidden', (tester) async {
      const diff = MaterialDiffSide(
        pieces: IMapConst({Role.pawn: 1}),
        score: 1,
        capturedPieces: IMapConst({}),
        checksGiven: null,
      );

      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: diff,
            materialDifferenceFormat: MaterialDifferenceFormat.hidden,
          ),
        ),
      );

      expect(find.byType(Row), findsNothing);
      expect(find.byType(MaterialDifferenceDisplay), findsOneWidget);
    });

    testWidgets('renders empty score and no pieces when diff is null', (tester) async {
      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: null,
            materialDifferenceFormat: MaterialDifferenceFormat.materialDifference,
          ),
        ),
      );

      expect(find.byType(Row), findsOneWidget);
      expect(find.text(''), findsOneWidget);
      expect(find.byIcon(LichessIcons.chess_pawn), findsNothing);
    });

    testWidgets('renders material difference pieces and positive score', (tester) async {
      const diff = MaterialDiffSide(
        pieces: IMapConst({Role.rook: 1, Role.pawn: 2}),
        score: 7,
        capturedPieces: IMapConst({Role.queen: 1}),
        checksGiven: null,
      );

      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: diff,
            materialDifferenceFormat: MaterialDifferenceFormat.materialDifference,
          ),
        ),
      );

      expect(find.byIcon(LichessIcons.chess_rook), findsOneWidget);
      expect(find.byIcon(LichessIcons.chess_pawn), findsNWidgets(2));
      // capturedPieces should NOT be rendered in materialDifference mode
      expect(find.byIcon(LichessIcons.chess_queen), findsNothing);
      expect(find.text('+7'), findsOneWidget);
    });

    testWidgets('renders captured pieces when format is capturedPieces', (tester) async {
      const diff = MaterialDiffSide(
        pieces: IMapConst({Role.rook: 1}),
        score: 5,
        capturedPieces: IMapConst({Role.bishop: 1, Role.pawn: 1}),
        checksGiven: null,
      );

      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: diff,
            materialDifferenceFormat: MaterialDifferenceFormat.capturedPieces,
          ),
        ),
      );

      expect(find.byIcon(LichessIcons.chess_bishop), findsOneWidget);
      expect(find.byIcon(LichessIcons.chess_pawn), findsOneWidget);
      expect(find.byIcon(LichessIcons.chess_rook), findsNothing);
      expect(find.text('+5'), findsOneWidget);
    });

    testWidgets('renders no plus sign for zero or negative score', (tester) async {
      const diff = MaterialDiffSide(
        pieces: IMapConst({Role.pawn: 1}),
        score: 0,
        capturedPieces: IMapConst({}),
        checksGiven: null,
      );

      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: diff,
            materialDifferenceFormat: MaterialDifferenceFormat.materialDifference,
          ),
        ),
      );

      expect(find.text(''), findsOneWidget);
      expect(find.text('+0'), findsNothing);
    });

    testWidgets('renders check markers when checksGiven is set', (tester) async {
      const diff = MaterialDiffSide(
        pieces: IMapConst({}),
        score: 0,
        capturedPieces: IMapConst({}),
        checksGiven: 2,
      );

      await tester.pumpWidget(
        wrap(
          const MaterialDifferenceDisplay(
            materialDiff: diff,
            materialDifferenceFormat: MaterialDifferenceFormat.materialDifference,
          ),
        ),
      );

      // Two check markers rendered as king icons.
      expect(find.byIcon(LichessIcons.chess_king), findsNWidgets(2));
    });
  });
}
