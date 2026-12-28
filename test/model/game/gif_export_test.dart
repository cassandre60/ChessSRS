import 'package:chess_srs/src/model/game/gif_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GifExportOptions', () {
    test('stores option flags', () {
      const options = GifExportOptions(
        playerNames: true,
        showPlayerRatings: false,
        moveAnnotations: true,
        chessClock: false,
      );

      expect(options.playerNames, isTrue);
      expect(options.showPlayerRatings, isFalse);
      expect(options.moveAnnotations, isTrue);
      expect(options.chessClock, isFalse);
    });

    test('supports value equality and copyWith', () {
      const a = GifExportOptions(
        playerNames: true,
        showPlayerRatings: true,
        moveAnnotations: true,
        chessClock: true,
      );
      const b = GifExportOptions(
        playerNames: true,
        showPlayerRatings: true,
        moveAnnotations: true,
        chessClock: true,
      );
      final c = a.copyWith(chessClock: false, moveAnnotations: false);

      expect(a, equals(b));
      expect(c.chessClock, isFalse);
      expect(c.moveAnnotations, isFalse);
      expect(c.playerNames, isTrue);
      expect(c.showPlayerRatings, isTrue);
      expect(c, isNot(equals(a)));
    });
  });
}
