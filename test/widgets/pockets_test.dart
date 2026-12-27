import 'package:chess_srs/src/model/settings/board_preferences.dart';
import 'package:chess_srs/src/widgets/pockets.dart';
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

class _FakeBoardPreferences extends BoardPreferences {
  _FakeBoardPreferences(this.prefs);

  final BoardPrefs prefs;

  @override
  BoardPrefs build() => prefs;
}

void main() {
  group('PocketsMenu', () {
    testWidgets('renders five non-king roles for the side', (tester) async {
      final app = await makeTestProviderScope(
        tester,
        overrides: {
          boardPreferencesProvider: boardPreferencesProvider.overrideWith(
            () => _FakeBoardPreferences(BoardPrefs.defaults),
          ),
        },
        child: const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PocketsMenu(
                pockets: Pockets.empty,
                side: Side.white,
                sideToMove: Side.white,
                playerSide: PlayerSide.both,
                squareSize: 40,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(PocketsMenu), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whitequeen')), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whiterook')), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whitebishop')), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whiteknight')), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whitepawn')), findsOneWidget);
      expect(find.byKey(const ValueKey('pocket-whiteking')), findsNothing);
    });

    testWidgets('shows count badge only for pieces present in pockets', (tester) async {
      final pockets = Pockets.empty
          .increment(Side.white, Role.pawn)
          .increment(Side.white, Role.pawn)
          .increment(Side.white, Role.knight);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          boardPreferencesProvider: boardPreferencesProvider.overrideWith(
            () => _FakeBoardPreferences(BoardPrefs.defaults),
          ),
        },
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: PocketsMenu(
                pockets: pockets,
                side: Side.white,
                sideToMove: Side.white,
                playerSide: PlayerSide.both,
                squareSize: 40,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      // Roles with count 0 show no label.
      expect(find.text('0'), findsNothing);
    });

    testWidgets('pockets are non-interactive when it is not the player turn (OTB side)', (
      tester,
    ) async {
      final pockets = Pockets.empty
          .increment(Side.white, Role.pawn)
          .increment(Side.black, Role.pawn);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          boardPreferencesProvider: boardPreferencesProvider.overrideWith(
            () => _FakeBoardPreferences(BoardPrefs.defaults),
          ),
        },
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: PocketsMenu(
                pockets: pockets,
                side: Side.white,
                sideToMove: Side.black,
                playerSide: PlayerSide.both,
                squareSize: 40,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      final pointers = tester.widgetList<IgnorePointer>(
        find.descendant(of: find.byType(PocketsMenu), matching: find.byType(IgnorePointer)),
      );
      // All 5 pockets for white should ignore when it is black's turn in OTB mode.
      expect(pointers, isNotEmpty);
      expect(pointers.every((p) => p.ignoring), isTrue);
    });

    testWidgets('pockets are interactive for the player side when it is their turn', (
      tester,
    ) async {
      final pockets = Pockets.empty
          .increment(Side.white, Role.pawn)
          .increment(Side.black, Role.pawn);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          boardPreferencesProvider: boardPreferencesProvider.overrideWith(
            () => _FakeBoardPreferences(BoardPrefs.defaults),
          ),
        },
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: PocketsMenu(
                pockets: pockets,
                side: Side.white,
                sideToMove: Side.white,
                playerSide: PlayerSide.white,
                squareSize: 40,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      final pointers = tester.widgetList<IgnorePointer>(
        find.descendant(of: find.byType(PocketsMenu), matching: find.byType(IgnorePointer)),
      );
      // Pawn pocket has count > 0 and is interactive; others are count 0 so still ignored.
      final ignoringValues = pointers.map((p) => p.ignoring).toList();
      expect(ignoringValues.contains(false), isTrue);
      expect(ignoringValues.contains(true), isTrue);
    });

    testWidgets('highlights premove drop role for the side waiting to move', (tester) async {
      final pockets = Pockets.empty
          .increment(Side.white, Role.pawn)
          .increment(Side.white, Role.queen)
          .increment(Side.black, Role.pawn);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          boardPreferencesProvider: boardPreferencesProvider.overrideWith(
            () => _FakeBoardPreferences(BoardPrefs.defaults),
          ),
        },
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: PocketsMenu(
                pockets: pockets,
                side: Side.white,
                sideToMove: Side.black,
                playerSide: PlayerSide.both,
                squareSize: 40,
                premoveDropRole: Role.queen,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      // The per-role wrapper Container is colored for the premove drop role.
      final queenContainers = tester.widgetList<Container>(
        find.ancestor(
          of: find.byKey(const ValueKey('pocket-whitequeen')),
          matching: find.byType(Container),
        ),
      );
      final pawnContainers = tester.widgetList<Container>(
        find.ancestor(
          of: find.byKey(const ValueKey('pocket-whitepawn')),
          matching: find.byType(Container),
        ),
      );

      expect(queenContainers.any((c) => c.color != null), isTrue);
      expect(pawnContainers.any((c) => c.color != null), isFalse);
    });
  });
}
