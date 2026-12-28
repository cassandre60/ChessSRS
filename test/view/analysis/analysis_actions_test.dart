import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/view/analysis/analysis_actions.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('analysis actions', () {
    testWidgets('showContinueFromHereMenu shows play-against-computer action', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showContinueFromHereMenu(context, Variant.standard, kInitialFEN);
              },
              child: const Text('Open'),
            );
          },
        ),
      );
      await tester.pumpWidget(app);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Play against computer'), findsOneWidget);
    });
  });
}
