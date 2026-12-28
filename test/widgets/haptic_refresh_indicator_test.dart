import 'package:chess_srs/src/widgets/haptic_refresh_indicator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HapticRefreshIndicator', () {
    testWidgets('renders child inside a refresh indicator', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HapticRefreshIndicator(
            onRefresh: () async {},
            child: ListView(children: const [Text('hello')]),
          ),
        ),
      );

      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
    });

    testWidgets('invokes onRefresh when pulled down', (tester) async {
      var refreshed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HapticRefreshIndicator(
            onRefresh: () async {
              refreshed++;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 200, child: Text('content'))],
            ),
          ),
        ),
      );

      await tester.drag(find.text('content'), const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(refreshed, 1);
    });

    testWidgets('passes edgeOffset to the underlying indicator', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HapticRefreshIndicator(
            edgeOffset: 42,
            onRefresh: () async {},
            child: ListView(children: const [Text('offset')]),
          ),
        ),
      );

      final indicator = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      expect(indicator.edgeOffset, 42);
    });
  });
}
