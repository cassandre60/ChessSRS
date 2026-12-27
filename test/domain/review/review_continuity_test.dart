import 'package:chess_srs/src/domain/review/review_continuity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReviewContinuity', () {
    test('has stable values and order', () {
      expect(ReviewContinuity.values, const [
        ReviewContinuity.dueOnly,
        ReviewContinuity.fullLine,
      ]);
    });

    test('has stable names', () {
      expect(ReviewContinuity.dueOnly.name, 'dueOnly');
      expect(ReviewContinuity.fullLine.name, 'fullLine');
    });
  });
}
