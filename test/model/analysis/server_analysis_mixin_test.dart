import 'package:chess_srs/src/model/analysis/server_analysis_mixin.dart';
import 'package:chess_srs/src/model/analysis/server_analysis_service.dart';
import 'package:chess_srs/src/model/common/eval.dart';
import 'package:chess_srs/src/model/common/node.dart';
import 'package:chess_srs/src/model/game/game_socket_events.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeServerAnalysisState with ServerAnalysisMixinState {
  const _FakeServerAnalysisState(this.serverAnalysisSource);

  @override
  final ServerAnalysisSource? serverAnalysisSource;
}

class _TestServerAnalysisNotifier extends AsyncNotifier<_FakeServerAnalysisState>
    with ServerAnalysisMixin<_FakeServerAnalysisState> {
  _TestServerAnalysisNotifier(this._tree);

  final Root _tree;

  @override
  Root get positionTree => _tree;

  @override
  Future<_FakeServerAnalysisState> build() async => const _FakeServerAnalysisState(null);

  @override
  Future<void> onServerAnalysisEvent(ServerEvalEvent event) async {}

  IList<ExternalEval>? chartData() => makeAcplChartData();
}

void main() {
  group('ServerAnalysisMixin.makeAcplChartData', () {
    test('returns null when no mainline node has lichess analysis comments', () {
      final root = Root.fromPgnMoves('e4 e5 Nf3');

      final notifier = _TestServerAnalysisNotifier(root);

      expect(notifier.chartData(), isNull);
    });

    test('maps centipawn evals from lichess analysis comments', () {
      final root = Root.fromPgnMoves('e4 e5');

      final nodes = root.mainline.toList();
      nodes[0].lichessAnalysisComments = [
        const PgnComment(eval: PgnEvaluation.pawns(pawns: 0.35, depth: 20)),
      ];
      nodes[1].lichessAnalysisComments = [
        const PgnComment(eval: PgnEvaluation.pawns(pawns: -0.12, depth: 18)),
      ];

      final notifier = _TestServerAnalysisNotifier(root);
      final chart = notifier.chartData();

      expect(chart, isNotNull);
      expect(chart, hasLength(2));
      expect(chart![0].cp, 35);
      expect(chart[0].mate, isNull);
      expect(chart[0].depth, 20);
      expect(chart[1].cp, -12);
      expect(chart[1].mate, isNull);
      expect(chart[1].depth, 18);
    });

    test('maps mate evals and checkmate-without-eval nodes', () {
      // Fool's mate: 1. f3 e5 2. g4 Qh4#
      final root = Root.fromPgnMoves('f3 e5 g4 Qh4');

      final nodes = root.mainline.toList();
      // Mark first node as having analysis so the method does not return null.
      nodes[0].lichessAnalysisComments = [
        const PgnComment(eval: PgnEvaluation.pawns(pawns: -0.5, depth: 10)),
      ];
      // Give the mating move a mate eval.
      nodes[3].lichessAnalysisComments = [
        const PgnComment(eval: PgnEvaluation.mate(mate: 0, depth: 30)),
      ];

      final notifier = _TestServerAnalysisNotifier(root);
      final chart = notifier.chartData();

      expect(chart, isNotNull);
      expect(chart, hasLength(4));

      // f3: normal cp eval
      expect(chart![0].cp, -50);
      expect(chart[0].mate, isNull);

      // e5 and g4: no eval comments, not checkmate positions -> null cp/mate
      expect(chart[1].cp, isNull);
      expect(chart[1].mate, isNull);
      expect(chart[2].cp, isNull);
      expect(chart[2].mate, isNull);

      // Qh4#: mate eval is preserved
      expect(chart[3].cp, isNull);
      expect(chart[3].mate, 0);
      expect(chart[3].depth, 30);
    });

    test('uses checkmate hack when no eval is present on a checkmate node', () {
      // Fool's mate line where only the first node carries an analysis comment,
      // leaving the final checkmate node without an eval.
      final root = Root.fromPgnMoves('f3 e5 g4 Qh4');

      final nodes = root.mainline.toList();
      nodes[0].lichessAnalysisComments = [
        const PgnComment(eval: PgnEvaluation.pawns(pawns: 0.1, depth: 12)),
      ];
      // nodes[3] is checkmate but has no lichessAnalysisComments eval.

      final notifier = _TestServerAnalysisNotifier(root);
      final chart = notifier.chartData();

      expect(chart, isNotNull);
      expect(chart, hasLength(4));

      final mateNode = chart!.last;
      // Final position is checkmate and it's black's turn in the position after Qh4#?
      // After Qh4# white is checkmated (white to move in the resulting position).
      // The code uses: side == Side.white ? -1 : 1
      // Qh4 is played by black, so resulting position has white to move and is checkmate => mate = -1.
      expect(mateNode.cp, isNull);
      expect(mateNode.mate, -1);
    });
  });
}
