import 'package:chess_srs/src/widgets/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Shimmer', () {
    testWidgets('of returns null when there is no ancestor', (tester) async {
      late final BuildContext captured;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(Shimmer.of(captured), isNull);
    });

    testWidgets('renders child and exposes ancestor state', (tester) async {
      final key = GlobalKey<ShimmerState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Shimmer(key: key, child: const Text('content')),
        ),
      );

      expect(find.text('content'), findsOneWidget);

      final state = key.currentState;
      expect(state, isNotNull);
      expect(state!.isSized, isTrue);
      expect(state.size, isNot(Size.zero));

      final gradient = state.gradient;
      expect(gradient.colors, hasLength(3));
      expect(gradient.transform, isNotNull);

      // Let the repeating animation tick so the controller value advances.
      await tester.pump(const Duration(milliseconds: 200));
      final gradientAfterTick = state.gradient;
      expect(gradientAfterTick.transform, isNotNull);
    });

    testWidgets('builds an empty box when no child is provided', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Shimmer()));

      expect(find.byType(SizedBox), findsOneWidget);
    });
  });

  group('ShimmerLoading', () {
    testWidgets('shows child directly when not loading', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Shimmer(child: ShimmerLoading(isLoading: false, child: Text('loaded'))),
        ),
      );

      expect(find.text('loaded'), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('wraps child in a ShaderMask while loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Shimmer(
            child: ShimmerLoading(
              isLoading: true,
              child: Container(width: 100, height: 20, color: Colors.black),
            ),
          ),
        ),
      );
      // Advance the animation so the shimmer repaint listener fires.
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.byType(Container), findsOneWidget);
    });

    testWidgets('stops masking once loading completes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Shimmer(
            child: ShimmerLoading(
              isLoading: true,
              child: Container(width: 100, height: 20, color: Colors.black),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ShaderMask), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Shimmer(
            child: ShimmerLoading(
              isLoading: false,
              child: Container(width: 100, height: 20, color: Colors.black),
            ),
          ),
        ),
      );

      expect(find.byType(Container), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
    });
  });
}
