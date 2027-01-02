import 'package:chess_srs/src/design/design.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of SrsTopBar
/// (SPEC.md has no INV-xxx for top-bar rendering or interaction), so each
/// test below states the contract it pins instead of citing an unrelated
/// invariant id.
void main() {
  group('SrsTopBar', () {
    testWidgets('renders wordmark in place of the colour switch', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: SrsTopBar(wordmark: 'ChessSRS')),
      );
      await tester.pumpWidget(app);

      expect(find.text('ChessSRS'), findsOneWidget);
      expect(find.byType(SrsColourSwitch), findsNothing);
    });

    testWidgets('renders colour switch and due count when scoped', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: SrsTopBar(activeSide: Side.white, dueCount: 7)),
      );
      await tester.pumpWidget(app);

      expect(find.byType(SrsColourSwitch), findsOneWidget);
      expect(find.textContaining('7'), findsOneWidget);
    });

    testWidgets('practice mode shows exit action and completed count', (WidgetTester tester) async {
      var exited = false;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: SrsTopBar(
            activeSide: Side.black,
            isPracticeMode: true,
            showScopeAndDue: true,
            compactHud: true,
            completedCount: 3,
            onExitPractice: () {
              exited = true;
            },
          ),
        ),
      );
      await tester.pumpWidget(app);

      // The practice label is rendered and acts as the exit control.
      expect(find.textContaining('3 done'), findsOneWidget);

      // Tapping the practice control triggers the exit callback. The visible
      // label is l10n.practice; the semantics label is mobileReviewExitPractice.
      final practiceLabel = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().toLowerCase().contains('practice'),
      );
      if (practiceLabel.evaluate().isNotEmpty) {
        await tester.tap(practiceLabel.first);
      } else {
        // Fallback: tap the semantics node that carries the exit label.
        final exitFinder = find.bySemanticsLabel('Exit practice');
        expect(exitFinder, findsOneWidget);
        await tester.tap(exitFinder);
      }
      await tester.pump();

      expect(exited, isTrue);
    });

    testWidgets('overflow and colour square callbacks fire', (WidgetTester tester) async {
      Side? pressedSide;
      var overflowPressed = false;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: SrsTopBar(
            activeSide: Side.white,
            dueCount: 0,
            onSidePressed: (side) {
              pressedSide = side;
            },
            onOverflowPressed: () {
              overflowPressed = true;
            },
          ),
        ),
      );
      await tester.pumpWidget(app);

      // Tap the black square (second ColourSquare target).
      await tester.tap(find.bySemanticsLabel('Black repertoire'));
      await tester.pump();
      expect(pressedSide, Side.black);

      // Tap the settings/overflow button.
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pump();
      expect(overflowPressed, isTrue);
    });
  });
}
