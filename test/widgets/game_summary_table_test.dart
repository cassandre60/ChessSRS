import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/game/player.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/styles/lichess_colors.dart';
import 'package:chess_srs/src/view/user/user_or_profile_screen.dart';
import 'package:chess_srs/src/widgets/game_summary_table.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of GameSummaryTable
/// (SPEC.md has no INV-xxx for the analysis summary table), so each test
/// states the contract it pins instead of citing an unrelated invariant id.
void main() {
  // Minimal analysis: only the mandatory counters, no optional server stats.
  const minimalAnalysis = (
    white: PlayerAnalysis(inaccuracies: 0, mistakes: 0, blunders: 0),
    black: PlayerAnalysis(inaccuracies: 0, mistakes: 0, blunders: 0),
  );

  group('GameSummaryTable', () {
    testWidgets('renders player names, title and game result', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameSummaryTable(
            pgnHeaders: const {
              'White': 'ZeusBot',
              'WhiteTitle': 'BOT',
              'Black': 'Alice',
              'Result': '1-0',
            }.lock,
            playersAnalysis: minimalAnalysis,
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.textContaining('ZeusBot', findRichText: true), findsOneWidget);
      expect(find.textContaining('BOT', findRichText: true), findsOneWidget);
      expect(find.textContaining('Alice', findRichText: true), findsOneWidget);
      expect(find.text('1-0'), findsOneWidget);
    });

    testWidgets('renders accuracy, phases, mistake counters and ACPL', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameSummaryTable(
            pgnHeaders: const {'White': 'Alice', 'Black': 'Bob', 'Result': '1/2-1/2'}.lock,
            playersAnalysis: (
              white: const PlayerAnalysis(
                inaccuracies: 1,
                mistakes: 2,
                blunders: 3,
                accuracy: 90,
                acpl: 23,
                phases: (opening: 91, middlegame: 88, endgame: 74),
              ),
              black: const PlayerAnalysis(
                inaccuracies: 4,
                mistakes: 5,
                blunders: 6,
                accuracy: 72,
                acpl: 45,
                phases: (opening: 60, middlegame: 52, endgame: 40),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      // The label is a Text.rich with a trailing WidgetSpan (info icon), so
      // its plain text is 'Accuracy' plus an object replacement character.
      expect(find.textContaining('Accuracy', findRichText: true), findsOneWidget);
      expect(find.text('90%'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);

      expect(find.text('Opening'), findsOneWidget);
      expect(find.text('91%'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('Middlegame'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
      expect(find.text('52%'), findsOneWidget);
      expect(find.text('Endgame'), findsOneWidget);
      expect(find.text('74%'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);

      expect(find.text('Inaccuracies'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Mistakes'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Blunders'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);

      expect(find.text('Average centipawn loss'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);

      // Phase accuracy colour coding: >= 85 good, >= 70 inaccuracy,
      // >= 55 mistake, otherwise blunder.
      expect(tester.widget<Text>(find.text('91%')).style?.color, LichessColors.good);
      expect(tester.widget<Text>(find.text('74%')).style?.color, LichessColors.inaccuracy);
      expect(tester.widget<Text>(find.text('60%')).style?.color, LichessColors.mistake);
      expect(tester.widget<Text>(find.text('52%')).style?.color, LichessColors.blunder);
    });

    testWidgets('omits optional rows when server analysis has no accuracies', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameSummaryTable(
            pgnHeaders: const {'White': 'Alice', 'Black': 'Bob', 'Result': '*'}.lock,
            playersAnalysis: minimalAnalysis,
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.textContaining('Accuracy', findRichText: true), findsNothing);
      expect(find.text('Opening'), findsNothing);
      expect(find.text('Middlegame'), findsNothing);
      expect(find.text('Endgame'), findsNothing);
      expect(find.text('Average centipawn loss'), findsNothing);

      // The mistake counters are always rendered.
      expect(find.text('Inaccuracies'), findsOneWidget);
      expect(find.text('Mistakes'), findsOneWidget);
      expect(find.text('Blunders'), findsOneWidget);
    });

    testWidgets('tapping a known player name opens the profile screen', (
      WidgetTester tester,
    ) async {
      const user = LightUser(id: UserId('alice'), name: 'Alice');
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: GameSummaryTable(
            pgnHeaders: const {'White': 'Alice', 'Black': 'Bob', 'Result': '*'}.lock,
            playersAnalysis: minimalAnalysis,
            whiteUser: user,
          ),
        ),
      );
      await tester.pumpWidget(app);

      await tester.tap(find.textContaining('Alice', findRichText: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(UserOrProfileScreen), findsOneWidget);
    });
  });
}
