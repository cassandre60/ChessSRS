import 'dart:convert';

import 'package:chess_srs/src/model/analysis/analysis_preferences.dart';
import 'package:chess_srs/src/model/analysis/server_analysis_service.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:chess_srs/src/view/analysis/server_analysis.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('WaitingForServerAnalysis', () {
    testWidgets('renders waiting message and progress indicator', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const Scaffold(body: WaitingForServerAnalysis()),
      );

      await tester.pumpWidget(app);
      // Image.asset may throw in test environment; the text/progress still render.
      tester.takeException();
      await tester.pump();

      expect(find.text('Waiting for analysis'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('ServerAnalysisSummary', () {
    testWidgets('shows disabled message when server analysis is unavailable', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ServerAnalysisSummary(
            serverAnalysisSource: null,
            playersAnalysis: null,
            pgnHeaders: const IMapConst({}),
            acplChartParams: null,
            onRequestServerAnalysis: () async {},
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Computer analysis disabled'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('shows enable button when source exists but analysis is disabled', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        defaultPreferences: {
          PrefCategory.analysis.storageKey: jsonEncode(
            AnalysisPrefs.defaults.copyWith(enableServerAnalysis: false).toJson(),
          ),
        },
        home: Scaffold(
          body: ServerAnalysisSummary(
            serverAnalysisSource: const ServerAnalysisSource.game(gameId: GameId('12345678')),
            playersAnalysis: null,
            pgnHeaders: const IMapConst({}),
            acplChartParams: null,
            onRequestServerAnalysis: () async {},
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Computer analysis disabled'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Enable'), findsOneWidget);
    });
  });
}
