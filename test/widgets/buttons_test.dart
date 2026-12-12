import 'dart:async';

import 'package:chess_srs/src/widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SemanticIconButton', () {
    testWidgets('renders icon and exposes semantics label as tooltip', (tester) async {
      var pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SemanticIconButton(
              icon: const Icon(Icons.close),
              semanticsLabel: 'Close dialog',
              onPressed: () => pressed++,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byTooltip('Close dialog'), findsOneWidget);

      await tester.tap(find.byType(SemanticIconButton));
      await tester.pump();

      expect(pressed, 1);
    });

    testWidgets('does not call onPressed when disabled', (tester) async {
      const pressed = 0;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SemanticIconButton(
              icon: Icon(Icons.close),
              semanticsLabel: 'Close dialog',
              onPressed: null,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SemanticIconButton));
      await tester.pump();

      expect(pressed, 0);
    });
  });

  group('OpacityButton', () {
    testWidgets('calls onPressed on tap up', (tester) async {
      var pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OpacityButton(
              semanticsLabel: 'Retry',
              onPressed: () => pressed++,
              child: const Text('Tap me'),
            ),
          ),
        ),
      );

      expect(find.text('Tap me'), findsOneWidget);

      await tester.tap(find.text('Tap me'));
      await tester.pump();

      expect(pressed, 1);
    });

    testWidgets('reduces opacity while pressed and restores on cancel', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OpacityButton(
              semanticsLabel: 'Retry',
              onPressed: () {},
              child: const Text('Hold'),
            ),
          ),
        ),
      );

      double opacityOf(WidgetTester tester) {
        final animated = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
        return animated.opacity;
      }

      expect(opacityOf(tester), 1.0);

      final gesture = await tester.startGesture(tester.getCenter(find.text('Hold')));
      await tester.pump();
      expect(opacityOf(tester), 0.5);

      await gesture.cancel();
      await tester.pump();
      expect(opacityOf(tester), 1.0);
    });
  });

  group('RepeatButton', () {
    testWidgets('invokes onLongPress on long press', (tester) async {
      var calls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RepeatButton(
              onLongPress: () => calls++,
              triggerDelays: const [Duration(milliseconds: 50)],
              holdDelay: const Duration(milliseconds: 50),
              child: const SizedBox(width: 100, height: 100, child: Text('Hold')),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(find.text('Hold')));
      // Trigger long press recognition.
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls, greaterThanOrEqualTo(1));

      // Release to stop periodic timer.
      await gesture.up();
      await tester.pump();
      final callsAfterRelease = calls;

      // No further calls after release.
      await tester.pump(const Duration(milliseconds: 200));
      expect(calls, callsAfterRelease);
    });
  });

  group('LoadingButtonBuilder', () {
    testWidgets('shows loading state while fetch is in progress', (tester) async {
      final completer = Completer<String>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingButtonBuilder<String>(
              fetchData: () => completer.future,
              builder: (context, isLoading, fetchData) {
                return ElevatedButton(
                  onPressed: isLoading ? null : fetchData,
                  child: isLoading ? const Text('Loading') : const Text('Load'),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Load'), findsOneWidget);
      expect(find.text('Loading'), findsNothing);

      await tester.tap(find.text('Load'));
      await tester.pump();

      expect(find.text('Loading'), findsOneWidget);

      completer.complete('done');
      await tester.pump();
      await tester.pump();

      expect(find.text('Load'), findsOneWidget);
    });

    testWidgets('exposes initialFuture as loading', (tester) async {
      final completer = Completer<int>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingButtonBuilder<int>(
              initialFuture: completer.future,
              fetchData: () => Future.value(1),
              builder: (context, isLoading, fetchData) {
                return Text(isLoading ? 'busy' : 'idle');
              },
            ),
          ),
        ),
      );

      expect(find.text('busy'), findsOneWidget);

      completer.complete(42);
      await tester.pump();
      await tester.pump();

      expect(find.text('idle'), findsOneWidget);
    });
  });
}
