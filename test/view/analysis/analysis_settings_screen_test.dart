import 'package:chess_srs/src/model/analysis/analysis_controller.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/view/analysis/analysis_settings_screen.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('AnalysisSettingsScreen', () {
    testWidgets('renders analysis settings rows', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const AnalysisSettingsScreen(
          AnalysisOptions.pgn(
            id: StringId('settings-test'),
            orientation: Side.white,
            pgn: '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6',
            isComputerAnalysisAllowed: false,
            variant: Variant.standard,
          ),
        ),
      );

      await tester.pumpWidget(app);
      // Let the analysis controller resolve.
      await tester.pump();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Show engine lines'), findsOneWidget);
      expect(find.text('Small board'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Opening explorer'), findsOneWidget);
    });
  });
}
