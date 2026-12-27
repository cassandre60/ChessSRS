// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/domain/repertoire_move.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RepertoireMove', () {
    group('uci', () {
      test('returns from+to when no promotion', () {
        const move = RepertoireMove(from: 'e2', to: 'e4');
        expect(move.uci, 'e2e4');
      });

      test('includes promotion piece when present', () {
        const move = RepertoireMove(from: 'e7', to: 'e8', promotion: 'q');
        expect(move.uci, 'e7e8q');
      });
    });

    group('normalizeUci', () {
      test('maps standard castling UCI to king-takes-rook notation (INV-033)', () {
        expect(RepertoireMove.normalizeUci('e1g1'), 'e1h1');
        expect(RepertoireMove.normalizeUci('e1c1'), 'e1a1');
        expect(RepertoireMove.normalizeUci('e8g8'), 'e8h8');
        expect(RepertoireMove.normalizeUci('e8c8'), 'e8a8');
      });

      test('leaves non-castling moves unchanged', () {
        expect(RepertoireMove.normalizeUci('e2e4'), 'e2e4');
        expect(RepertoireMove.normalizeUci('e7e8q'), 'e7e8q');
        expect(RepertoireMove.normalizeUci('a2a3'), 'a2a3');
      });
    });

    group('matches', () {
      test('matches identical squares and promotion', () {
        const a = RepertoireMove(from: 'e2', to: 'e4', san: 'e4');
        const b = RepertoireMove(from: 'e2', to: 'e4');
        expect(a.matches(b), isTrue);
      });

      test('matches case-insensitively', () {
        const a = RepertoireMove(from: 'E2', to: 'E4');
        const b = RepertoireMove(from: 'e2', to: 'e4');
        expect(a.matches(b), isTrue);
      });

      test('matches standard and king-takes-rook castling notations (INV-033)', () {
        const standardKingside = RepertoireMove(from: 'e1', to: 'g1', san: 'O-O');
        const rookKingside = RepertoireMove(from: 'e1', to: 'h1');
        expect(standardKingside.matches(rookKingside), isTrue);
        expect(rookKingside.matches(standardKingside), isTrue);

        const standardQueenside = RepertoireMove(from: 'e1', to: 'c1', san: 'O-O-O');
        const rookQueenside = RepertoireMove(from: 'e1', to: 'a1');
        expect(standardQueenside.matches(rookQueenside), isTrue);
        expect(rookQueenside.matches(standardQueenside), isTrue);
      });

      test('does not match different destinations', () {
        const a = RepertoireMove(from: 'e2', to: 'e4');
        const b = RepertoireMove(from: 'e2', to: 'e3');
        expect(a.matches(b), isFalse);
      });

      test('does not match when promotion differs', () {
        const queen = RepertoireMove(from: 'e7', to: 'e8', promotion: 'q');
        const rook = RepertoireMove(from: 'e7', to: 'e8', promotion: 'r');
        const none = RepertoireMove(from: 'e7', to: 'e8');
        expect(queen.matches(rook), isFalse);
        expect(queen.matches(none), isFalse);
      });
    });

    group('copyWith', () {
      test('copies selected fields and preserves others', () {
        const original = RepertoireMove(from: 'e2', to: 'e4', promotion: null, san: 'e4');

        final moved = original.copyWith(to: 'e3', san: 'e3');
        expect(moved.from, 'e2');
        expect(moved.to, 'e3');
        expect(moved.promotion, isNull);
        expect(moved.san, 'e3');

        final promoted = original.copyWith(promotion: 'q');
        expect(promoted.from, 'e2');
        expect(promoted.to, 'e4');
        expect(promoted.promotion, 'q');
        expect(promoted.san, 'e4');
      });

      test('returns an equal move when no fields are overridden', () {
        const original = RepertoireMove(from: 'g1', to: 'f3', san: 'Nf3');
        final copy = original.copyWith();
        expect(copy, original);
        expect(copy.san, 'Nf3');
      });
    });

    group('equality and hashCode', () {
      test('equals by from/to/promotion only (san is display metadata)', () {
        const a = RepertoireMove(from: 'e2', to: 'e4', san: 'e4');
        const b = RepertoireMove(from: 'e2', to: 'e4', san: 'P-K4');
        const c = RepertoireMove(from: 'e2', to: 'e4');
        expect(a, equals(b));
        expect(a, equals(c));
        expect(a.hashCode, b.hashCode);
      });

      test('not equal when squares or promotion differ', () {
        const base = RepertoireMove(from: 'e2', to: 'e4');
        expect(base == const RepertoireMove(from: 'd2', to: 'd4'), isFalse);
        expect(base == const RepertoireMove(from: 'e7', to: 'e8', promotion: 'q'), isFalse);
        expect(
          const RepertoireMove(from: 'e7', to: 'e8', promotion: 'q') ==
              const RepertoireMove(from: 'e7', to: 'e8', promotion: 'r'),
          isFalse,
        );
      });
    });

    group('toString', () {
      test('includes SAN when present', () {
        const move = RepertoireMove(from: 'e2', to: 'e4', san: 'e4');
        expect(move.toString(), 'RepertoireMove(e2e4 / e4)');
      });

      test('omits SAN when absent', () {
        const move = RepertoireMove(from: 'e2', to: 'e4');
        expect(move.toString(), 'RepertoireMove(e2e4)');
      });
    });
  });
}
