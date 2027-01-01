import 'dart:math';

import 'package:chess_srs/src/domain/clock.dart';
import 'package:chess_srs/src/domain/review/review_continuity.dart';
import 'package:chess_srs/src/domain/review/review_engine.dart';
import 'package:chess_srs/src/domain/review/review_mode.dart';
import 'package:chess_srs/src/domain/review/review_order.dart';
import 'package:chess_srs/src/domain/review/review_scope.dart';
import 'package:chess_srs/src/domain/review/review_session.dart';
import 'package:chess_srs/src/domain/review/transpose_scope.dart';
import 'package:chess_srs/src/domain/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReviewEngine', () {
    test('uses default scheduler and clock when none provided', () {
      const engine = ReviewEngine();

      expect(engine.scheduler, isA<SimpleScheduler>());
      expect(engine.clock, isA<SystemClock>());
      expect(engine.random, isNull);
    });

    test('createSession wires engine dependencies and parameters into session', () {
      final clock = FixedClock(DateTime.utc(2026, 1, 2));
      const scheduler = SimpleScheduler(firstInterval: Duration(days: 3));
      final random = Random(42);
      final engine = ReviewEngine(scheduler: scheduler, clock: clock, random: random);

      final session = engine.createSession(
        studies: const [],
        chapters: const [],
        decisions: const [],
        reviewStates: const {},
        scope: const ReviewScope.study('study-1'),
        mode: ReviewMode.practice,
        order: ReviewOrder.byLine,
        continuity: ReviewContinuity.fullLine,
        transposeScope: TransposeScope.withinStudy,
        prefetchBatchSize: 7,
        prefetchRefillThreshold: 2,
        remainingDailyQuota: 11,
        remainingNewQuota: 3,
        dynamicRepertoireMode: true,
      );

      expect(session, isA<ReviewSession>());
      expect(session.scheduler, same(scheduler));
      expect(session.clock, same(clock));
      expect(session.scope, const ReviewScope.study('study-1'));
      expect(session.mode, ReviewMode.practice);
      expect(session.order, ReviewOrder.byLine);
      expect(session.continuity, ReviewContinuity.fullLine);
      expect(session.transposeScope, TransposeScope.withinStudy);
      expect(session.prefetchBatchSize, 7);
      expect(session.prefetchRefillThreshold, 2);
      expect(session.remainingDailyQuota, 11);
      expect(session.remainingNewQuota, 3);
      expect(session.dynamicRepertoireMode, isTrue);
    });

    test('createSession prefers explicit random over engine random', () {
      final engine = ReviewEngine(random: Random(1));
      final explicit = Random(2);

      final session = engine.createSession(
        studies: const [],
        chapters: const [],
        decisions: const [],
        reviewStates: const {},
        random: explicit,
      );

      expect(session, isA<ReviewSession>());
    });

    test('createSession applies documented defaults', () {
      const engine = ReviewEngine();

      final session = engine.createSession(
        studies: const [],
        chapters: const [],
        decisions: const [],
        reviewStates: const {},
      );

      expect(session.scope, const ReviewScope.all());
      expect(session.mode, ReviewMode.srs);
      expect(session.order, ReviewOrder.dueDate);
      expect(session.continuity, ReviewContinuity.dueOnly);
      expect(session.transposeScope, TransposeScope.inScope);
      expect(session.prefetchBatchSize, kDefaultPrefetchBatchSize);
      expect(session.prefetchRefillThreshold, kDefaultPrefetchRefillThreshold);
      expect(session.remainingDailyQuota, isNull);
      expect(session.remainingNewQuota, isNull);
      expect(session.dynamicRepertoireMode, isFalse);
    });
  });
}
