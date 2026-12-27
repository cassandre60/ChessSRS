import 'package:chess_srs/src/domain/review/transpose_scope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TransposeScope', () {
    test('has stable values and order', () {
      expect(TransposeScope.values, const [
        TransposeScope.off,
        TransposeScope.withinStudy,
        TransposeScope.inScope,
      ]);
    });

    test('has stable names', () {
      expect(TransposeScope.off.name, 'off');
      expect(TransposeScope.withinStudy.name, 'withinStudy');
      expect(TransposeScope.inScope.name, 'inScope');
    });
  });
}
