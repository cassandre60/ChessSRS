import 'package:chess_srs/src/model/account/account_preferences.dart';
import 'package:chess_srs/src/model/common/eval.dart';
import 'package:chess_srs/src/view/engine/engine_lines.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('Engineline', () {
    testWidgets('empty line renders a fixed-height placeholder', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: Engineline.empty()),
      );
      await tester.pumpWidget(app);

      expect(find.byType(Engineline), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
      expect(find.byType(Text), findsNothing);
      expect(tester.getSize(find.byType(Engineline)).height, kEngineLineHeight);
    });

    testWidgets('renders eval and principal variation, tapping reports first move', (tester) async {
      Move? tapped;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Engineline(
            (move) => tapped = move,
            Chess.initial,
            const PvData(moves: IListConst(['e2e4', 'e7e5']), cp: 50),
          ),
        ),
        overrides: {
          pieceNotationProvider: pieceNotationProvider.overrideWith((ref) => PieceNotation.letter),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('+0.5'), findsOneWidget);
      expect(find.text('1. e4 e5 '), findsOneWidget);
      expect(tapped, isNull);

      await tester.tap(find.byType(InkWell));
      await tester.pump();

      expect(tapped, Move.parse('e2e4'));
    });
  });
}
