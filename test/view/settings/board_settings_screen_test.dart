import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/view/settings/board_settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(tester, home: const BoardSettingsScreen()),
    );
    await tester.pumpAndSettle();
  }

  group('BoardSettingsScreen', () {
    testWidgets('renders the Diagram head and key board setting rows', (tester) async {
      await open(tester);

      expect(find.byType(SrsPageHead), findsOneWidget);
      expect(find.text('Board'), findsOneWidget);
      expect(find.text('Piece set'), findsOneWidget);
      expect(find.byType(SrsSettingsRow), findsWidgets);
    });

    testWidgets('shows board preference switches and board theme value', (tester) async {
      await open(tester);

      // Board coordinates and piece animation are always present.
      expect(find.byType(SrsSwitch), findsWidgets);

      // The board theme row shows the current theme label as its value and is tappable.
      final rows = tester.widgetList<SrsSettingsRow>(find.byType(SrsSettingsRow)).toList();
      final boardRow = rows.firstWhere((r) => r.label == 'Board');
      expect(boardRow.value, isNotNull);
      expect(boardRow.onTap, isNotNull);
    });
  });
}
