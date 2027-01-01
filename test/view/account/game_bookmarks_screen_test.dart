import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/common/speed.dart';
import 'package:chess_srs/src/model/game/exported_game.dart';
import 'package:chess_srs/src/model/game/game.dart';
import 'package:chess_srs/src/model/game/game_bookmarks.dart';
import 'package:chess_srs/src/model/game/game_status.dart';
import 'package:chess_srs/src/model/game/player.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/account/game_bookmarks_screen.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';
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
    white: const Player(
      name: 'Alice',
      user: LightUser(id: UserId('alice'), name: 'Alice'),
    ),
    black: const Player(
      name: 'Bob',
      user: LightUser(id: UserId('bob'), name: 'Bob'),
    ),
    variant: Variant.standard,
    winner: Side.white,
  ),
  pov: Side.white,
);

class _FakeGameBookmarksPaginator extends GameBookmarksPaginator {
  _FakeGameBookmarksPaginator(this._state);

  final GameBookmarksPaginatorState _state;

  @override
  Future<GameBookmarksPaginatorState> build() async => _state;

  @override
  Future<void> getNext() async {}

  @override
  void removeBookmark(GameId id) {}
}

void main() {
  group('GameBookmarksScreen', () {
    testWidgets('shows empty state when there are no bookmarks', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameBookmarksScreen(nbBookmarks: 0),
        overrides: {
          gameBookmarksPaginatorProvider: gameBookmarksPaginatorProvider.overrideWith(
            () => _FakeGameBookmarksPaginator(
              const GameBookmarksPaginatorState(
                gameList: IListConst([]),
                isLoading: false,
                hasMore: false,
                hasError: false,
              ),
            ),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      final context = tester.element(find.byType(GameBookmarksScreen));
      final l10n = AppLocalizations.of(context);

      expect(find.text(l10n.nbBookmarks(0)), findsOneWidget);
      expect(find.text('No games found'), findsOneWidget);
    });

    testWidgets('renders bookmarked games', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameBookmarksScreen(nbBookmarks: 1),
        overrides: {
          gameBookmarksPaginatorProvider: gameBookmarksPaginatorProvider.overrideWith(
            () => _FakeGameBookmarksPaginator(
              GameBookmarksPaginatorState(
                gameList: <LightExportedGameWithPov>[_game('game0001')].lock,
                isLoading: false,
                hasMore: false,
                hasError: false,
              ),
            ),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      final context = tester.element(find.byType(GameBookmarksScreen));
      final l10n = AppLocalizations.of(context);

      expect(find.text(l10n.nbBookmarks(1)), findsOneWidget);
      expect(find.text('No games found'), findsNothing);
      // pov is white, so the tile shows the opponent (black): Bob.
      expect(find.text('Bob'), findsOneWidget);
    });
  });
}
