import 'package:chess_srs/src/widgets/adaptive_bottom_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BottomSheetScrollableContainer', () {
    testWidgets('renders children inside a scroll view and safe area', (WidgetTester tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BottomSheetScrollableContainer(
              scrollController: controller,
              children: const [Text('First'), Text('Second')],
            ),
          ),
        ),
      );

      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(ListBody), findsOneWidget);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);

      final scrollView = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollView.controller, same(controller));
      expect(scrollView.padding, const EdgeInsets.symmetric(vertical: 16.0));
    });

    testWidgets('applies custom padding', (WidgetTester tester) async {
      const padding = EdgeInsets.all(24.0);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BottomSheetScrollableContainer(padding: padding, children: [Text('Only')]),
          ),
        ),
      );

      final scrollView = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollView.padding, padding);
    });
  });

  group('BottomSheetContextMenuAction', () {
    testWidgets('invokes callback and pops the route by default', (WidgetTester tester) async {
      var pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: BottomSheetContextMenuAction(
                            icon: Icons.delete,
                            onPressed: () => pressed++,
                            child: const Text('Delete'),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('does not pop when closeOnPressed is false', (WidgetTester tester) async {
      var pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: BottomSheetContextMenuAction(
                            icon: Icons.edit,
                            closeOnPressed: false,
                            onPressed: () => pressed++,
                            child: const Text('Edit'),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(find.text('Edit'), findsOneWidget);
    });
  });
}
