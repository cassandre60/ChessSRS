import 'package:chess_srs/src/model/explorer/tablebase_repository.dart';
import 'package:chess_srs/src/network/connectivity.dart';
import 'package:chess_srs/src/view/explorer/tablebase_view.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_provider_scope.dart';

void main() {
  group('TablebaseView', () {
    // Position does not matter for the null-entry states under test.
    const position = Chess.initial;

    testWidgets('shows offline message when tablebase is unavailable offline', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TablebaseView(position: position),
        overrides: {
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(false),
          tablebaseProvider: tablebaseProvider.overrideWith((ref, request) => null),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Tablebase is not available offline.'), findsOneWidget);
      expect(find.text('Position not in tablebase.'), findsNothing);
    });

    testWidgets('shows not-in-tablebase message when online and no entry', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TablebaseView(position: position),
        overrides: {
          isDeviceOnlineProvider: isDeviceOnlineProvider.overrideWithValue(true),
          tablebaseProvider: tablebaseProvider.overrideWith((ref, request) => null),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Position not in tablebase.'), findsOneWidget);
      expect(find.text('Tablebase is not available offline.'), findsNothing);
    });
  });
}
