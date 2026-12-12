import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/game/game_share_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('GameShareService.rawPgn', () {
    test('returns decoded PGN for a successful response', () async {
      const pgn = '[Event "Casual Game"]\n\n1. e4 e5 *';

      final mockClient = MockClient((request) {
        expect(request.method, 'GET');
        expect(request.url.path, '/game/export/Huk88k3D');
        expect(request.url.queryParameters['evals'], '0');
        expect(request.url.queryParameters['clocks'], '0');
        return mockResponse(pgn, 200);
      });

      final container = await lichessClientContainer(mockClient);
      addTearDown(container.dispose);
      final service = container.read(gameShareServiceProvider);

      final result = await service.rawPgn(const GameId('Huk88k3D'));

      expect(result, pgn);
    });

    test('throws when the server does not return 200', () async {
      final mockClient = MockClient((request) {
        return mockResponse('nope', 404);
      });

      final container = await lichessClientContainer(mockClient);
      addTearDown(container.dispose);
      final service = container.read(gameShareServiceProvider);

      await expectLater(() => service.rawPgn(const GameId('Huk88k3D')), throwsA(isA<Exception>()));
    });
  });

  group('GameShareService.annotatedPgn', () {
    test('requests the literate export and returns decoded PGN', () async {
      const pgn = '[Event "Rated Game"]\n\n1. d4 { Good move. } d5 *';

      final mockClient = MockClient((request) {
        expect(request.method, 'GET');
        expect(request.url.path, '/game/export/g2bzFol8');
        expect(request.url.queryParameters['literate'], '1');
        expect(request.url.queryParameters.containsKey('evals'), isFalse);
        expect(request.url.queryParameters.containsKey('clocks'), isFalse);
        return mockResponse(pgn, 200);
      });

      final container = await lichessClientContainer(mockClient);
      addTearDown(container.dispose);
      final service = container.read(gameShareServiceProvider);

      final result = await service.annotatedPgn(const GameId('g2bzFol8'));

      expect(result, pgn);
    });
  });
}
