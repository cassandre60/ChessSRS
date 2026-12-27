import 'package:chess_srs/src/widgets/popover.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('showPopover', () {
    testWidgets('shows body wrapped in a transparent Material', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return TextButton(
                  onPressed: () => showPopover<void>(
                    context: context,
                    bodyBuilder: (_) => const Text('popover body'),
                    backgroundColor: Colors.white,
                  ),
                  child: const Text('open'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('popover body'), findsOneWidget);

      expect(
        find.ancestor(
          of: find.text('popover body'),
          matching: find.byWidgetPredicate(
            (w) => w is Material && w.type == MaterialType.transparency,
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
