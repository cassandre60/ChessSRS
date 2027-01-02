import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/view/settings/board_choice_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_provider_scope.dart';

/// No SPEC invariant names the board-choice picker (it is a settings UI), so
/// these tests pin the curated-theme contract stated in the screen itself.
void main() {
  group('BoardChoiceScreen', () {
    testWidgets('shows only the curated board themes', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardChoiceScreen());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Diagram'), findsOneWidget);
      expect(find.text('Wood'), findsOneWidget);
      expect(find.text('Paper'), findsOneWidget);
      expect(find.text('Slate'), findsOneWidget);

      // Non-curated themes must not appear in the picker.
      expect(find.text('Brown'), findsNothing);
      expect(find.text('Blue'), findsNothing);
      expect(find.text('Horsey'), findsNothing);
    });

    testWidgets('tapping a theme selects it', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(tester, home: const BoardChoiceScreen());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      bool isSelected(String label) {
        final row = tester.widget<SrsSettingsRow>(
          find.ancestor(of: find.text(label), matching: find.byType(SrsSettingsRow)),
        );
        return row.selected ?? false;
      }

      // Default board theme is Diagram, which is curated and therefore selected.
      expect(isSelected('Diagram'), isTrue);
      expect(isSelected('Wood'), isFalse);
      expect(isSelected('Paper'), isFalse);
      expect(isSelected('Slate'), isFalse);

      await tester.tap(find.text('Slate'));
      await tester.pumpAndSettle();

      expect(isSelected('Slate'), isTrue);
      expect(isSelected('Diagram'), isFalse);
      expect(isSelected('Wood'), isFalse);
      expect(isSelected('Paper'), isFalse);
    });
  });
}
