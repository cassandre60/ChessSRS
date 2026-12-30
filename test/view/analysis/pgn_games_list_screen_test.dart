import 'package:chess_srs/src/view/analysis/pgn_games_list_screen.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('PgnGamesListScreen', () {
    testWidgets('renders parsed game titles and subtitles', (tester) async {
      const pgn = '''
[Event "Test Event"]
[Site "Lichess"]
[Date "2024.01.01"]
[Round "1"]
[White "Alice"]
[Black "Bob"]
[Result "1-0"]

1. e4 e5 2. Nf3 Nc6 1-0

[Event "Another Event"]
[Site "Online"]
[Date "2024.02.02"]
[Round "?"]
[White "Carol"]
[Black "Dave"]
[Result "0-1"]

1. d4 d5 0-1
''';
      final games = PgnGame.parseMultiGameLazy(pgn).toIList();

      final app = await makeTestProviderScopeApp(tester, home: PgnGamesListScreen(games: games));

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.textContaining('Alice vs Bob'), findsOneWidget);
      expect(find.textContaining('Carol vs Dave'), findsOneWidget);
      expect(find.textContaining('1-0'), findsOneWidget);
      expect(find.textContaining('0-1'), findsOneWidget);
      expect(find.textContaining('Test Event'), findsOneWidget);
      expect(find.textContaining('Another Event'), findsOneWidget);
    });

    testWidgets('shows search bar and filters games when list is long', (tester) async {
      final buffer = StringBuffer();
      for (var i = 0; i < 6; i++) {
        buffer.writeln('''
[Event "Event $i"]
[Site "Site $i"]
[Date "2024.0${i + 1}.01"]
[Round "$i"]
[White "White$i"]
[Black "Black$i"]
[Result "*"]

1. e4 e5 *
''');
      }
      final games = PgnGame.parseMultiGameLazy(buffer.toString()).toIList();

      final app = await makeTestProviderScopeApp(tester, home: PgnGamesListScreen(games: games));

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // all 6 visible initially
      for (var i = 0; i < 6; i++) {
        expect(find.textContaining('White$i vs Black$i'), findsOneWidget);
      }

      // search for a specific player
      await tester.enterText(find.byType(EditableText).first, 'White3');
      await tester.pumpAndSettle();

      expect(find.textContaining('White3 vs Black3'), findsOneWidget);
      expect(find.textContaining('White0 vs Black0'), findsNothing);
      expect(find.textContaining('White5 vs Black5'), findsNothing);
    });
  });
}
