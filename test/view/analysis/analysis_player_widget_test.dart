import 'package:chess_srs/src/model/analysis/analysis_controller.dart';
import 'package:chess_srs/src/view/analysis/analysis_player_widget.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('playerWidgetsFromPgnHeaders', () {
    test('returns null widgets when no player names are present', () {
      final result = playerWidgetsFromPgnHeaders(
        pgnHeaders: IMap(const <String, String>{}),
        sideToMove: Side.white,
        whiteClock: null,
        blackClock: null,
      );

      expect(result.white, isNull);
      expect(result.black, isNull);
    });

    test('builds player widgets with result and clocks from headers', () {
      final result = playerWidgetsFromPgnHeaders(
        pgnHeaders: IMap(const {
          'White': 'Carlsen',
          'WhiteElo': '2864',
          'Black': 'Nepo',
          'BlackElo': '2793',
          'Result': '1-0',
        }),
        sideToMove: Side.black,
        whiteClock: const Duration(minutes: 5),
        blackClock: const Duration(minutes: 3),
      );

      expect(result.white, isNotNull);
      expect(result.black, isNotNull);

      expect(result.white!.player.name, 'Carlsen');
      expect(result.white!.player.rating, 2864);
      expect(result.white!.result, AnalysisGameResult.whiteWins);
      expect(result.white!.isSideToMove, isFalse);
      expect(result.white!.clock, const Duration(minutes: 5));

      expect(result.black!.player.name, 'Nepo');
      expect(result.black!.player.rating, 2793);
      expect(result.black!.result, AnalysisGameResult.whiteWins);
      expect(result.black!.isSideToMove, isTrue);
      expect(result.black!.clock, const Duration(minutes: 3));
    });
  });
}
