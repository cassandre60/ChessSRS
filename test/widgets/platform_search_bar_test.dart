import 'package:chess_srs/src/widgets/platform_search_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PlatformSearchBar', () {
    testWidgets('renders a search bar with leading icon and hint', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSearchBar(controller: controller, hintText: 'Search openings'),
          ),
        ),
      );

      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Search openings'), findsOneWidget);
      // No text yet, so no clear button.
      expect(find.byIcon(Icons.close), findsNothing);

      controller.dispose();
    });

    testWidgets('shows clear button when text is non-empty and clears by default', (tester) async {
      final controller = TextEditingController(text: 'sicilian');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PlatformSearchBar(controller: controller)),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(find.byIcon(Icons.close), findsNothing);

      controller.dispose();
    });

    testWidgets('calls onClear instead of clearing controller when provided', (tester) async {
      final controller = TextEditingController(text: 'caro');
      var cleared = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSearchBar(
              controller: controller,
              onClear: () {
                cleared++;
              },
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      expect(cleared, 1);
      // Custom onClear is responsible for clearing; controller stays unchanged.
      expect(controller.text, 'caro');
      expect(find.byIcon(Icons.close), findsOneWidget);

      controller.dispose();
    });

    testWidgets('forwards onChanged and onSubmitted callbacks', (tester) async {
      final controller = TextEditingController();
      String? changed;
      String? submitted;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSearchBar(
              controller: controller,
              onChanged: (value) => changed = value,
              onSubmitted: (value) => submitted = value,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(SearchBar), 'najdorf');
      expect(changed, 'najdorf');
      // Typing made the text non-empty; listener should rebuild to show clear.
      await tester.pump();
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(submitted, 'najdorf');

      controller.dispose();
    });
  });
}
