import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/engine/evaluation_context.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EvaluationContext', () {
    test('stores id, variant and initial position', () {
      const id = StringId('game-1');
      final position = Chess.initial;
      final context = EvaluationContext(
        id: id,
        variant: Variant.standard,
        initialPosition: position,
      );

      expect(context.id, id);
      expect(context.variant, Variant.standard);
      expect(context.initialPosition, position);
    });

    test('value equality is based on all fields', () {
      final a = EvaluationContext(
        id: const StringId('same'),
        variant: Variant.standard,
        initialPosition: Chess.initial,
      );
      final b = EvaluationContext(
        id: const StringId('same'),
        variant: Variant.standard,
        initialPosition: Chess.initial,
      );
      final differentId = EvaluationContext(
        id: const StringId('other'),
        variant: Variant.standard,
        initialPosition: Chess.initial,
      );
      final differentVariant = EvaluationContext(
        id: const StringId('same'),
        variant: Variant.chess960,
        initialPosition: Chess.initial,
      );
      final differentPosition = EvaluationContext(
        id: const StringId('same'),
        variant: Variant.standard,
        initialPosition: Chess.fromSetup(
          Setup.parseFen('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'),
        ),
      );

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(differentId)));
      expect(a, isNot(equals(differentVariant)));
      expect(a, isNot(equals(differentPosition)));
    });

    test('copyWith updates only the specified field', () {
      final original = EvaluationContext(
        id: const StringId('original'),
        variant: Variant.standard,
        initialPosition: Chess.initial,
      );

      final copied = original.copyWith(id: const StringId('copied'));

      expect(copied.id, const StringId('copied'));
      expect(copied.variant, original.variant);
      expect(copied.initialPosition, original.initialPosition);
      expect(original.id, const StringId('original'));
    });
  });
}
