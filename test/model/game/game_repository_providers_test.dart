import 'dart:convert';

import 'package:chess_srs/src/model/auth/auth_controller.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/game/exported_game.dart';
import 'package:chess_srs/src/model/game/game_repository.dart';
import 'package:chess_srs/src/model/game/game_repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGameRepository extends Mock implements GameRepository {}

ExportedGame _makeGame() {
  return ExportedGame.fromServerJson(
    jsonDecode('''
{"id":"qVChCOTc","rated":false,"source":"lobby","variant":"standard","speed":"blitz","perf":"blitz","createdAt":1673443822389,"lastMoveAt":1673444036416,"status":"mate","players":{"white":{"aiLevel":1},"black":{"user":{"name":"veloce","patron":true,"id":"veloce"},"rating":1435,"provisional":true}},"winner":"black","opening":{"eco":"C20","name":"King's Pawn Game: Wayward Queen Attack, Kiddie Countergambit","ply":4},"moves":"e4 e5 Qh5 Nf6 Qxe5+ Be7 b3 d6 Qb5+ Bd7 Qxb7 Nc6 Ba3 Rb8 Qa6 Nxe4 Bb2 O-O Nc3 Nb4 Nf3 Nxa6 Nd5 Nb4 Nxe7+ Qxe7 Nd4 Qf6 f4 Qe7 Ke2 Ng3+ Kd1 Nxh1 Bc4 Nf2+ Kc1 Qe1#","clocks":[18003,18003,17915,17627,17771,16691,17667,16243,17475,15459,17355,14779,17155,13795,16915,13267,14771,11955,14451,10995,14339,10203,13899,9099,12427,8379,12003,7547,11787,6691,11355,6091,11147,5763,10851,5099,10635,4657],"clock":{"initial":180,"increment":0,"totalTime":180},"division":{"middle":18,"end":42}}
''')
        as Map<String, dynamic>,
  );
}

void main() {
  group('archivedGameProvider', () {
    test('requests bookmarked game when logged in', () async {
      final repo = MockGameRepository();
      final game = _makeGame();
      when(
        () => repo.getGame(const GameId('abcd1234'), withBookmarked: true),
      ).thenAnswer((_) async => game);

      final container = ProviderContainer(
        overrides: [
          isLoggedInProvider.overrideWithValue(true),
          gameRepositoryProvider.overrideWith((ref) => repo),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        archivedGameProvider(const GameId('abcd1234')).future,
        (_, _) {},
      );
      addTearDown(subscription.close);

      final result = await subscription.read();

      expect(result, same(game));
      verify(() => repo.getGame(const GameId('abcd1234'), withBookmarked: true)).called(1);
      verifyNoMoreInteractions(repo);
    });

    test('requests game without bookmark when not logged in', () async {
      final repo = MockGameRepository();
      final game = _makeGame();
      when(
        () => repo.getGame(const GameId('abcd1234'), withBookmarked: false),
      ).thenAnswer((_) async => game);

      final container = ProviderContainer(
        overrides: [
          isLoggedInProvider.overrideWithValue(false),
          gameRepositoryProvider.overrideWith((ref) => repo),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        archivedGameProvider(const GameId('abcd1234')).future,
        (_, _) {},
      );
      addTearDown(subscription.close);

      final result = await subscription.read();

      expect(result, same(game));
      verify(() => repo.getGame(const GameId('abcd1234'), withBookmarked: false)).called(1);
      verifyNoMoreInteractions(repo);
    });
  });
}
