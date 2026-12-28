import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/common/speed.dart';
import 'package:chess_srs/src/model/game/game.dart';
import 'package:chess_srs/src/view/game/exported_game_title.dart';
import 'package:chess_srs/src/widgets/shimmer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

GameMeta _meta({required bool rated, Speed speed = Speed.classical, Perf perf = Perf.classical}) {
  return GameMeta(
    createdAt: DateTime(2021, 1, 1),
    rated: rated,
    variant: Variant.standard,
    speed: speed,
    perf: perf,
  );
}

void main() {
  group('ExportedGameTitle', () {
    testWidgets('shows perf label and casual mode for a regular game', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Center(child: ExportedGameTitle(meta: _meta(rated: false))),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Classical • Casual'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsNothing);
    });

    testWidgets('shows rated mode when the game is rated', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Center(child: ExportedGameTitle(meta: _meta(rated: true))),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('Classical • Rated'), findsOneWidget);
    });

    testWidgets('shows import label and date for an imported game', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Center(
            child: ExportedGameTitle(
              meta: _meta(rated: false),
              isImport: true,
              importDate: '1972.08.31',
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.text('IMPORT'), findsOneWidget);
      expect(find.text('August 31, 1972'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
    });
  });

  group('ExportedGameTitleLoading', () {
    testWidgets('renders a shimmer placeholder', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: Center(child: ExportedGameTitleLoading())),
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(ExportedGameTitleLoading), findsOneWidget);
      expect(find.byType(ShimmerLoading), findsOneWidget);
    });
  });
}
