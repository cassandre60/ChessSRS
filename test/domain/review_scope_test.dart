import 'package:chess_srs/src/domain/review/review_scope.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReviewScope', () {
    test('all() is aggregate and matches any study/chapter/opening/side (INV-030)', () {
      const scope = ReviewScope.all();

      expect(scope.isAggregate, isTrue);
      expect(scope.side, isNull);
      expect(scope.studyId, isNull);
      expect(scope.chapterId, isNull);
      expect(scope.openingFamily, isNull);

      expect(
        scope.matches(
          studyId: 'study-a',
          chapterId: 'ch-1',
          openingFamily: 'Sicilian Defense',
          side: Side.white,
        ),
        isTrue,
      );
      expect(scope.matches(studyId: 'study-b', chapterId: 'ch-2', side: null), isTrue);
    });

    test('white() and black() aggregate across active studies by side only (INV-030)', () {
      const white = ReviewScope.white();
      const black = ReviewScope.black();

      expect(white.isAggregate, isTrue);
      expect(black.isAggregate, isTrue);
      expect(white.side, Side.white);
      expect(black.side, Side.black);

      expect(white.matches(studyId: 's1', chapterId: 'c1', side: Side.white), isTrue);
      expect(white.matches(studyId: 's2', chapterId: 'c9', side: Side.white), isTrue);
      expect(white.matches(studyId: 's1', chapterId: 'c1', side: Side.black), isFalse);
      // An unresolvable (null) side must not leak into a side-scoped queue.
      expect(white.matches(studyId: 's1', chapterId: 'c1', side: null), isFalse);

      expect(black.matches(studyId: 's1', chapterId: 'c1', side: Side.black), isTrue);
      expect(black.matches(studyId: 's1', chapterId: 'c1', side: Side.white), isFalse);
    });

    test('study() isolates one study and can optionally restrict side', () {
      const anySide = ReviewScope.study('study-1');
      const whiteOnly = ReviewScope.study('study-1', side: Side.white);

      expect(anySide.isAggregate, isFalse);
      expect(anySide.studyId, 'study-1');
      expect(anySide.side, isNull);

      expect(anySide.matches(studyId: 'study-1', chapterId: 'c1', side: Side.black), isTrue);
      expect(anySide.matches(studyId: 'study-2', chapterId: 'c1', side: Side.white), isFalse);

      expect(whiteOnly.matches(studyId: 'study-1', chapterId: 'c1', side: Side.white), isTrue);
      expect(whiteOnly.matches(studyId: 'study-1', chapterId: 'c1', side: Side.black), isFalse);
      expect(whiteOnly.matches(studyId: 'study-2', chapterId: 'c1', side: Side.white), isFalse);
    });

    test('chapter() isolates one chapter within a study', () {
      const scope = ReviewScope.chapter(studyId: 'study-1', chapterId: 'ch-2');

      expect(scope.isAggregate, isFalse);
      expect(scope.studyId, 'study-1');
      expect(scope.chapterId, 'ch-2');

      expect(scope.matches(studyId: 'study-1', chapterId: 'ch-2', side: Side.white), isTrue);
      expect(scope.matches(studyId: 'study-1', chapterId: 'ch-3', side: Side.white), isFalse);
      expect(scope.matches(studyId: 'study-2', chapterId: 'ch-2', side: Side.white), isFalse);
    });

    test('opening() aggregates across studies with normalized names (INV-030)', () {
      const scope = ReviewScope.opening('Sicilian Defence', side: Side.white);

      expect(scope.isAggregate, isTrue);
      expect(scope.openingFamily, 'Sicilian Defence');

      expect(
        scope.matches(
          studyId: 's1',
          chapterId: 'c1',
          openingFamily: 'Sicilian Defense',
          side: Side.white,
        ),
        isTrue,
      );
      expect(
        scope.matches(
          studyId: 's2',
          chapterId: 'c9',
          openingFamily: '  sicilian defence  ',
          side: Side.white,
        ),
        isTrue,
      );
      expect(
        scope.matches(
          studyId: 's1',
          chapterId: 'c1',
          openingFamily: 'French Defense',
          side: Side.white,
        ),
        isFalse,
      );
      expect(
        scope.matches(
          studyId: 's1',
          chapterId: 'c1',
          openingFamily: 'Sicilian Defense',
          side: Side.black,
        ),
        isFalse,
      );
      expect(
        scope.matches(studyId: 's1', chapterId: 'c1', openingFamily: null, side: Side.white),
        isFalse,
      );
    });

    test('openingKey normalizes case, defence/defense, and surrounding whitespace', () {
      expect(ReviewScope.openingKey('Sicilian Defence'), 'sicilian defense');
      expect(ReviewScope.openingKey('  sicilian defense  '), 'sicilian defense');
      expect(ReviewScope.openingKey('CARO-KANN DEFENCE'), 'caro-kann defense');
    });

    test('value equality and hashCode are based on study/chapter/opening/side', () {
      expect(const ReviewScope.all(), equals(const ReviewScope.all()));
      expect(const ReviewScope.white(), equals(const ReviewScope.white()));
      expect(const ReviewScope.white(), isNot(equals(const ReviewScope.black())));

      expect(
        const ReviewScope.study('s1', side: Side.white),
        equals(const ReviewScope.study('s1', side: Side.white)),
      );
      expect(
        const ReviewScope.study('s1', side: Side.white),
        isNot(equals(const ReviewScope.study('s1', side: Side.black))),
      );
      expect(
        const ReviewScope.chapter(studyId: 's1', chapterId: 'c1'),
        equals(const ReviewScope.chapter(studyId: 's1', chapterId: 'c1')),
      );
      expect(
        const ReviewScope.opening('Sicilian Defence', side: Side.white),
        equals(const ReviewScope.opening('Sicilian Defence', side: Side.white)),
      );

      expect(
        const ReviewScope.study('s1', side: Side.white).hashCode,
        equals(const ReviewScope.study('s1', side: Side.white).hashCode),
      );
    });

    test('toString exposes scope fields for debugging', () {
      expect(
        const ReviewScope.chapter(studyId: 's1', chapterId: 'c2', side: Side.black).toString(),
        'ReviewScope(study: s1, chapter: c2, opening: null, side: Side.black)',
      );
    });
  });
}
