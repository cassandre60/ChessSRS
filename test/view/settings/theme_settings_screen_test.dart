import 'package:chess_srs/src/view/settings/theme_settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(tester, home: const ThemeSettingsScreen()),
    );
    await tester.pumpAndSettle();
  }

  group('ThemeSettingsScreen', () {
    testWidgets('renders key settings rows and color controls', (tester) async {
      await open(tester);

      expect(find.text('Board'), findsOneWidget);
      expect(find.text('Piece set'), findsOneWidget);
      expect(find.text('Drawn shape color'), findsOneWidget);
      expect(find.text('Show border'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Brightness'), findsOneWidget);
      expect(find.text('Hue'), findsOneWidget);
      expect(find.byType(Slider), findsNWidgets(2));
    });

    testWidgets('brightness and hue labels reflect their slider values', (tester) async {
      await open(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
      // Brightness then hue (in list order).
      expect(sliders.length, 2);

      final brightness = sliders[0];
      final hue = sliders[1];
      expect(find.text('${(brightness.value * 100).round()}%'), findsOneWidget);
      expect(find.text('${hue.value.round()}\u00b0'), findsOneWidget);
    });
  });
}
