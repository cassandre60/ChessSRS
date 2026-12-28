import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/common/speed.dart';
import 'package:chess_srs/src/model/game/exported_game.dart';
import 'package:chess_srs/src/model/game/game.dart';
import 'package:chess_srs/src/model/game/game_status.dart';
import 'package:chess_srs/src/model/game/player.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/game/game_list_tile.dart';
import 'package:chess_srs/src/view/user/recent_games.dart';

import '../../test_provider_scope.dart';

LightExportedGameWithPov _game(String id) => (
  game: LightExportedGame(
    id: GameId(id),
    source: GameSource.lobby,
    rated: false,
    speed: Speed.classical,
    perf: Perf.classical,
    createdAt: DateTime.utc(2021),
    lastMoveAt: DateTime.utc(2021),
    status: GameStatus.mate,
    white: const Player(name: 'Alice'),
    black: const Player(name: 'Bob'),
    variant: Variant.standard,
    winner: Side.white,
  ),
  pov: Side.white,
);

void main() {
  group('RecentGamesWidget', () {
    testWidgets('shows loading skeleton', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RecentGamesWidget(recentGames: AsyncLoading(), user: null, nbOfGames: 0),
      );
      await tester.pumpWidget(app);

      // SrsGroupHeader uppercases its title.
      expect(find.text('RECENT GAMES'), findsOneWidget);
      expect(find.byType(SrsRowRule), findsNWidgets(10));
    });

    testWidgets('shows error message on failure', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RecentGamesWidget(
          recentGames: AsyncError('boom', StackTrace.empty),
          user: null,
          nbOfGames: 0,
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Could not load recent games.'), findsOneWidget);
    });

    testWidgets('renders nothing when there are no games', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: RecentGamesWidget(
          recentGames: AsyncData(IList<LightExportedGameWithPov>(const [])),
          user: null,
          nbOfGames: 0,
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('RECENT GAMES'), findsNothing);
      expect(find.text('Recent games'), findsNothing);
      expect(find.byType(GameListTile), findsNothing);
    });

    testWidgets('shows recent games list when data is available', (tester) async {
      final recentGames = AsyncData(<LightExportedGameWithPov>[_game('abcd1234')].lock);

      final app = await makeTestProviderScopeApp(
        tester,
        home: RecentGamesWidget(recentGames: recentGames, user: null, nbOfGames: 1),
      );
      await tester.pumpWidget(app);

      expect(find.text('Recent games'), findsOneWidget);
      expect(find.byType(GameListTile), findsOneWidget);
    });
  });
}
