import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/explorer/opening_explorer.dart';
import 'package:chess_srs/src/view/explorer/opening_explorer_widgets.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('OpeningNameHeader', () {
    testWidgets('renders the eco and name', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: OpeningNameHeader(
            opening: LightOpening(eco: 'B55', name: 'Sicilian Defense'),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('B55 Sicilian Defense'), findsOneWidget);
    });

    testWidgets('shows no link icon for the start position', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(
          body: OpeningNameHeader(
            opening: LightOpening(eco: '', name: 'Starting position'),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byIcon(Icons.open_in_browser_outlined), findsNothing);
    });
  });

  group('ExplorerMessage', () {
    testWidgets('displays the message', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: ExplorerMessage('No openings found')),
      );
      await tester.pumpWidget(app);

      expect(find.text('No openings found'), findsOneWidget);
    });
  });

  group('OpeningExplorerMoveTable', () {
    testWidgets('renders the moves', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: OpeningExplorerMoveTable(
            moves: IList(const [
              OpeningMove(uci: 'g1f3', san: 'Nf3', white: 50, draws: 10, black: 40),
            ]),
            whiteWins: 50,
            draws: 10,
            blackWins: 40,
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Nf3'), findsOneWidget);
    });
  });

  group('IndexingIndicator', () {
    testWidgets('renders without error', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: IndexingIndicator()),
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
