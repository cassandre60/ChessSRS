import 'package:chess_srs/src/view/analysis/analysis_options.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reviewPositionPgn', () {
    test('wraps a FEN as a single-position PGN', () {
      expect(reviewPositionPgn(kInitialFEN), '[FEN "$kInitialFEN"]\n\n*');
    });
  });

  group('movesToPgn', () {
    test('returns only the result for an empty move list from the initial position', () {
      expect(movesToPgn(const []), '*');
    });

    test('formats a standard opening sequence with move numbers', () {
      expect(movesToPgn(const ['e4', 'e5', 'Nf3']), '1. e4 e5 2. Nf3 *');
    });

    test('prefixes a non-initial starting FEN as a SetUp header', () {
      const scandiFen = 'rnbqkbnr/ppp1pppp/8/3p4/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
      final pgn = movesToPgn(const ['exd5'], startingFen: scandiFen);

      expect(pgn, contains('[SetUp "1"]'));
      expect(pgn, contains('[FEN "$scandiFen"]'));
      expect(pgn, endsWith('2. exd5 *'));
    });

    test('falls back to plain ply numbering when moves are illegal from the root', () {
      // "Qh4" is not legal from the initial position; formatting must still
      // produce a stable PGN rather than throwing.
      expect(movesToPgn(const ['Qh4', 'e5']), '1. Qh4 e5 *');
    });

    test('numbers a black-to-move starting position correctly', () {
      const afterE4 = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1';
      final pgn = movesToPgn(const ['e5', 'Nf3'], startingFen: afterE4);

      expect(pgn, contains('[SetUp "1"]'));
      expect(pgn, endsWith('1... e5 2. Nf3 *'));
    });
  });
}
