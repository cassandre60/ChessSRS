import 'package:chess_srs/src/persistence/study_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StudyRepository contract types', () {
    test('TallyDecision record exposes decision identity fields', () {
      const TallyDecision decision = (
        id: 'd-1',
        studyId: 's-1',
        chapterId: 'c-1',
        canonicalId: 'canon-1',
      );

      expect(decision.id, 'd-1');
      expect(decision.studyId, 's-1');
      expect(decision.chapterId, 'c-1');
      expect(decision.canonicalId, 'canon-1');
    });

    test('ChapterDueCounts record preserves documented status totals', () {
      // A lapsed position can be both learned and due, and not fresh.
      const ChapterDueCounts counts = (chapterId: 'c-1', total: 10, learned: 7, due: 4, fresh: 2);

      expect(counts.chapterId, 'c-1');
      expect(counts.total, 10);
      expect(counts.learned, 7);
      expect(counts.due, 4);
      expect(counts.fresh, 2);
      // Documented invariant: learned is not the complement of fresh.
      expect(counts.learned + counts.fresh, isNot(counts.total));
    });

    test('NodeRef record exposes chapter/node identity and rank', () {
      const NodeRef ref = (chapterId: 'c-9', nodeId: 'n-3', nodeRank: 2);

      expect(ref.chapterId, 'c-9');
      expect(ref.nodeId, 'n-3');
      expect(ref.nodeRank, 2);
    });
  });
}
