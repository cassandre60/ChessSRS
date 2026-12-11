import 'package:chess_srs/src/model/analysis/common_analysis_state.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/node.dart';
import 'package:chess_srs/src/model/common/uci.dart';
import 'package:chess_srs/src/model/engine/evaluation_preferences.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';

/// Minimal concrete [CommonAnalysisState] that exposes the
/// [AnalysisExplosionMixin] for unit testing.
class _FakeAnalysisState with AnalysisExplosionMixin implements CommonAnalysisState {
  _FakeAnalysisState({
    required this.variant,
    required this.lastMove,
    required this.currentPath,
    required this.analysisRoot,
  });

  @override
  final Variant variant;
  @override
  final Move? lastMove;
  @override
  final UciPath currentPath;
  @override
  final ViewRoot? analysisRoot;

  @override
  bool isEngineAvailable(EngineEvaluationPrefState prefs) => false;

  @override
  Position? get currentPosition => null;

  @override
  AnalysisCurrentNodeInterface get currentNode =>
      throw UnimplementedError('not needed by explosionSquares');

  @override
  Side get pov => Side.white;

  @override
  bool get engineInThreatMode => false;
}

Branch _branchFromSan(Position position, String san) {
  final move = position.parseSan(san);
  if (move == null) {
    throw ArgumentError('Illegal SAN "$san" for ${position.fen}');
  }
  return Branch(sanMove: SanMove(san, move), position: position.playUnchecked(move));
}

void main() {
  group('AnalysisExplosionMixin.explosionSquares', () {
    test('returns null when the variant is not atomic', () {
      final root = Root(position: Chess.initial);
      final e4 = _branchFromSan(root.position, 'e4');
      root.addChild(e4);
      final viewRoot = root.view;
      final path = UciPath.fromId(e4.id);

      final state = _FakeAnalysisState(
        variant: Variant.standard,
        lastMove: e4.sanMove.move,
        currentPath: path,
        analysisRoot: viewRoot,
      );

      expect(state.explosionSquares, isNull);
    });

    test('returns null when there is no last move', () {
      final root = Root(position: Atomic.initial);
      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: null,
        currentPath: UciPath.empty,
        analysisRoot: root.view,
      );

      expect(state.explosionSquares, isNull);
    });

    test('returns null when the current path is empty', () {
      final lastMove = Move.parse('e2e4')!;
      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: lastMove,
        currentPath: UciPath.empty,
        analysisRoot: Root(position: Atomic.initial).view,
      );

      expect(state.explosionSquares, isNull);
    });

    test('returns null when the analysis root is unavailable', () {
      final lastMove = Move.parse('e2e4')!;
      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: lastMove,
        currentPath: UciPath.fromIds([UciCharPair.fromMove(lastMove)]),
        analysisRoot: null,
      );

      expect(state.explosionSquares, isNull);
    });

    test('returns null when the parent position is not atomic', () {
      // A standard-chess root paired with the atomic variant flag should not
      // produce explosion squares (the parent position type is authoritative).
      final root = Root(position: Chess.initial);
      final e4 = _branchFromSan(root.position, 'e4');
      root.addChild(e4);
      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: e4.sanMove.move,
        currentPath: UciPath.fromId(e4.id),
        analysisRoot: root.view,
      );

      expect(state.explosionSquares, isNull);
    });

    test('returns the squares exploded by an atomic capture', () {
      // 1. e4 d5 2. exd5? in atomic is a capture that explodes around d5.
      final root = Root(position: Atomic.initial);
      final e4 = _branchFromSan(root.position, 'e4');
      root.addChild(e4);
      final d5 = _branchFromSan(e4.position, 'd5');
      e4.addChild(d5);
      final exd5 = _branchFromSan(d5.position, 'exd5');
      d5.addChild(exd5);

      final path = UciPath.fromIds([e4.id, d5.id, exd5.id]);
      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: exd5.sanMove.move,
        currentPath: path,
        analysisRoot: root.view,
      );

      final squares = state.explosionSquares;
      final expected = (d5.position as Atomic).explosionSquares(exd5.sanMove.move).squares.toISet();

      expect(squares, isNotNull);
      expect(squares, equals(expected));
      // Sanity: the capture square itself is part of the atomic explosion.
      expect(squares, contains(Square.d5));
    });

    test('returns null for a non-capturing atomic move', () {
      final root = Root(position: Atomic.initial);
      final e4 = _branchFromSan(root.position, 'e4');
      root.addChild(e4);

      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: e4.sanMove.move,
        currentPath: UciPath.fromId(e4.id),
        analysisRoot: root.view,
      );

      expect(state.explosionSquares, isNull);
    });

    test('uses the root position when the capture is the first move', () {
      // Construct an atomic position where a capture is legal from the root.
      // Position after 1. e4 d5 leaves exd5 legal from d5's position; instead
      // we build a root that is already that position so the capture is at
      // path size 1 and the mixin must fall back to root.position.
      final setupRoot = Root(position: Atomic.initial);
      final e4 = _branchFromSan(setupRoot.position, 'e4');
      final d5 = _branchFromSan(e4.position, 'd5');
      final positionBeforeCapture = d5.position; // atomic position after 1.e4 d5

      final root = Root(position: positionBeforeCapture);
      final exd5 = _branchFromSan(root.position, 'exd5');
      root.addChild(exd5);

      final state = _FakeAnalysisState(
        variant: Variant.atomic,
        lastMove: exd5.sanMove.move,
        currentPath: UciPath.fromId(exd5.id),
        analysisRoot: root.view,
      );

      final expected = (positionBeforeCapture as Atomic)
          .explosionSquares(exd5.sanMove.move)
          .squares
          .toISet();

      expect(state.explosionSquares, equals(expected));
      expect(state.explosionSquares, contains(Square.d5));
    });
  });
}
