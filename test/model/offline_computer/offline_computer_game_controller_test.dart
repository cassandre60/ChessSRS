// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/speed.dart';
import 'package:chess_srs/src/model/common/time_increment.dart';
import 'package:chess_srs/src/model/engine/opponent_level.dart';
import 'package:chess_srs/src/model/game/game.dart';
import 'package:chess_srs/src/model/game/game_status.dart';
import 'package:chess_srs/src/model/offline_computer/offline_computer_game_controller.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const e4 = NormalMove(from: Square.e2, to: Square.e4);
  final positionAfterE4 = Variant.standard.initialPosition.playUnchecked(e4);

  OfflineComputerGameState twoStepState({bool isEngineThinking = false}) {
    final base = OfflineComputerGameState.initial(
      opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
      playerSide: Side.white,
    );
    return base.copyWith(
      game: base.game.copyWith(
        steps: [
          base.game.steps.first,
          GameStep(position: positionAfterE4, sanMove: const SanMove('e4', e4)),
        ].lock,
      ),
      isEngineThinking: isEngineThinking,
    );
  }

  group('OfflineComputerGameState.initial', () {
    test('creates a casual standard game with an infinite clock by default', () {
      final state = OfflineComputerGameState.initial(
        opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
        playerSide: Side.white,
      );

      expect(state.game.id.value, startsWith('ocg_'));
      expect(state.game.steps.length, 1);
      expect(state.game.steps.first.position.fen, Variant.standard.initialPosition.fen);
      expect(state.game.initialFen, isNull);
      expect(state.game.status, GameStatus.started);
      expect(state.game.meta.variant, Variant.standard);
      expect(state.game.meta.speed, Speed.classical);
      expect(state.game.meta.clock, isNull);
      expect(state.game.meta.rated, isFalse);
      expect(state.game.casual, isTrue);
      expect(state.game.practiceMode, isFalse);
      expect(state.game.playerSide, Side.white);
      expect(state.game.enginePlayer.user?.id.value, 'stockfish');
    });

    test('keeps a custom initial FEN and derives the variant from it', () {
      const fen = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1';
      final state = OfflineComputerGameState.initial(
        opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
        playerSide: Side.black,
        initialFen: fen,
      );

      expect(state.game.initialFen, fen);
      expect(state.game.meta.variant, Variant.fromPosition);
      expect(state.currentPosition.fen, fen);
      expect(state.turn, Side.black);
    });

    test('serializes a chess960 game into an explicit initial FEN', () {
      final state = OfflineComputerGameState.initial(
        opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
        playerSide: Side.white,
        variant: Variant.chess960,
      );

      expect(state.game.meta.variant, Variant.chess960);
      expect(state.game.initialFen, isNotNull);
      expect(state.game.initialFen, state.currentPosition.fen);
      expect(state.game.steps.first.position.rule, Rule.chess);
    });

    test('derives speed and clock metadata from a time control', () {
      final state = OfflineComputerGameState.initial(
        opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
        playerSide: Side.white,
        timeIncrement: const TimeIncrement(480, 0),
      );

      expect(state.game.meta.speed, Speed.rapid);
      expect(state.game.meta.clock, isNotNull);
      expect(state.game.meta.clock!.initial, const Duration(seconds: 480));
      expect(state.game.meta.clock!.increment, Duration.zero);
    });
  });

  group('OfflineComputerGameState step navigation', () {
    test('fresh state has no history and no analysis data', () {
      final state = OfflineComputerGameState.initial(
        opponentSpec: const StockfishOpponentSpec(StockfishLevel.level3),
        playerSide: Side.white,
      );

      expect(state.stepCursor, 0);
      expect(state.turn, Side.white);
      expect(state.finished, isFalse);
      expect(state.canGoBack, isFalse);
      expect(state.canGoForward, isFalse);
      expect(state.canTakeback, isFalse);
      expect(state.lastMove, isNull);
      expect(state.moves, isEmpty);
      expect(state.currentAnalysis, isNull);
      expect(state.practiceComment, isNull);
      expect(state.hintMoves, isNull);
      expect(state.hintSquare, isNull);
      expect(state.currentMaterialDiff(Side.white), isNull);
    });

    test('navigating to the last step exposes the played move', () {
      final state = twoStepState().copyWith(stepCursor: 1);

      expect(state.canGoBack, isTrue);
      expect(state.canGoForward, isFalse);
      expect(state.currentPosition.fen, positionAfterE4.fen);
      expect(state.turn, Side.black);
      expect(state.moves, ['e4']);
      final lastMove = state.lastMove;
      expect(lastMove, isA<NormalMove>());
      final NormalMove normalLastMove = lastMove! as NormalMove;
      expect(normalLastMove.from, Square.e2);
      expect(normalLastMove.to, Square.e4);
    });

    test('takeback is allowed between moves but not while the engine thinks', () {
      expect(twoStepState().canTakeback, isTrue);
      expect(twoStepState(isEngineThinking: true).canTakeback, isFalse);
      expect(twoStepState().copyWith(isEvaluatingMove: true).canTakeback, isFalse);
    });

    test('hint square tracks the from-square of normal moves only', () {
      final state = twoStepState();

      expect(state.copyWith(hintMove: e4).hintSquare, Square.e2);
      expect(
        state
            .copyWith(
              hintMove: const DropMove(to: Square.d1, role: Role.queen),
            )
            .hintSquare,
        isNull,
      );
    });
  });
}
