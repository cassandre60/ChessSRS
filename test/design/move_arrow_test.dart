import 'package:chess_srs/src/design/move_arrow.dart';
import 'package:chess_srs/src/design/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _testApp(Widget child, {bool disableAnimations = true}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: SrsTheme(
        colors: SrsColors.light(SrsAccent.ultramarine),
        child: Center(child: SizedBox(width: 320, height: 320, child: child)),
      ),
    ),
  );
}

void main() {
  group('SrsMoveArrow', () {
    testWidgets('renders a CustomPaint for a valid move', (tester) async {
      await tester.pumpWidget(_testApp(const SrsMoveArrow(from: 'e2', to: 'e4')));
      await tester.pumpAndSettle();

      expect(find.byType(SrsMoveArrow), findsOneWidget);
      expect(
        find.descendant(of: find.byType(SrsMoveArrow), matching: find.byType(CustomPaint)),
        findsOneWidget,
      );
    });

    testWidgets('renders when board is flipped (whiteAtBottom false)', (tester) async {
      await tester.pumpWidget(
        _testApp(const SrsMoveArrow(from: 'g1', to: 'f3', whiteAtBottom: false)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SrsMoveArrow), findsOneWidget);
      expect(find.byType(CustomPaint), findsOneWidget);
    });

    testWidgets('animates when animations are enabled', (tester) async {
      await tester.pumpWidget(
        _testApp(const SrsMoveArrow(from: 'd2', to: 'd4'), disableAnimations: false),
      );
      // Mid-animation frame.
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(SrsMoveArrow), findsOneWidget);

      // Complete the animation.
      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsOneWidget);
    });
  });
}
