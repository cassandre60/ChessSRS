import 'dart:convert';
import 'dart:io';

import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/engine/engine_utils.dart';
import 'package:chess_srs/src/model/engine/evaluation_preferences.dart';
import 'package:chess_srs/src/model/engine/opponent_level.dart';
import 'package:chess_srs/src/model/engine/weights_service.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:chess_srs/src/view/analysis/engine_settings_widget.dart';
import 'package:chess_srs/src/view/settings/engine_settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../binding.dart';
import '../../model/engine/fake_weights_service.dart';
import '../../test_provider_scope.dart';

/// A [StockfishNnueService] whose answers come from fields, not from the disk.
class FakeStockfishNnueService implements StockfishNnueService {
  FakeStockfishNnueService({
    this.verified = false,
    this.filesOnDisk = false,
    this.downloadSucceeds = true,
  });

  /// What [checkNNUEFile] reports.
  bool verified;

  /// What [hasNNUEFilesOnDisk] reports.
  bool filesOnDisk;

  /// Whether a download [downloadNNUEFile] is asked for succeeds.
  bool downloadSucceeds;

  int downloadCalls = 0;
  int deleteCalls = 0;

  final ValueNotifier<double> _progress = ValueNotifier(0.0);

  @override
  ValueListenable<double> get nnueDownloadProgress => _progress;

  @override
  bool get isDownloadingNNUEFile => _progress.value > 0.0 && _progress.value < 1.0;

  @override
  File get nnueFile => File('/fake/nnue/${StockfishNnueFakePaths.nnueFileName}');

  @override
  Future<bool> hasOutdatedNNUEFiles() async => !verified && filesOnDisk;

  @override
  Future<bool> hasNNUEFilesOnDisk() async => filesOnDisk;

  @override
  Future<bool> checkNNUEFile() async => verified;

  @override
  Future<bool> downloadNNUEFile({bool inBackground = true}) async {
    downloadCalls++;
    if (!downloadSucceeds) return false;
    verified = true;
    filesOnDisk = true;
    return true;
  }

  @override
  Future<void> deleteNNUEFiles() async {
    deleteCalls++;
    verified = false;
    filesOnDisk = false;
  }
}

/// Names the fake needs without reaching into the real service's constants.
class StockfishNnueFakePaths {
  static const nnueFileName = 'fake.nnue';
}

String jsonEncodeEnginePrefs(ChessEnginePref enginePref) =>
    jsonEncode(EngineEvaluationPrefState.defaults.copyWith(enginePref: enginePref).toJson());

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  Future<void> open(
    WidgetTester tester, {
    FakeStockfishNnueService? nnue,
    FakeMaiaWeightsService? maia,
    ChessEnginePref enginePref = ChessEnginePref.sfLight,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const EngineSettingsScreen(),
      defaultPreferences: {
        PrefCategory.engineEvaluation.storageKey: jsonEncodeEnginePrefs(enginePref),
      },
      overrides: {
        if (nnue != null)
          stockfishNnueServiceProvider: stockfishNnueServiceProvider.overrideWithValue(nnue),
        if (maia != null)
          maiaWeightsServiceProvider: maiaWeightsServiceProvider.overrideWithValue(maia),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  SrsSettingsRow rowWithText(WidgetTester tester, String label) =>
      tester.widget<SrsSettingsRow>(find.widgetWithText(SrsSettingsRow, label));

  testWidgets(
    'shows the engine choice and the Stockfish sliders, and nothing about NNUE or Maia by default',
    (tester) async {
      await open(tester, nnue: FakeStockfishNnueService());

      expect(find.byType(SrsPageHead), findsOneWidget);
      expect(find.text('Chess engine'), findsOneWidget);

      // The engine row names the current engine, which needs no download.
      expect(rowWithText(tester, 'Engine').value, ChessEnginePref.sfLight.label);
      expect(find.text(ChessEnginePref.sfLight.label), findsOneWidget);

      // The Stockfish sliders are there and carry their current values.
      expect(find.text('STOCKFISH'), findsOneWidget);
      final sliders = tester.widgetList<SrsSliderRow>(find.byType(SrsSliderRow)).toList();
      expect(
        sliders.where((s) => s.label == 'Search time').map((s) => s.format(s.value)),
        contains('4s'),
      );
      expect(sliders.where((s) => s.values.length == 4).map((s) => s.value), contains(2));

      // The default engine is the light one, so there is no NNUE row to show.
      expect(find.text('Download NNUE file'), findsNothing);
      expect(find.text('NNUE file downloaded'), findsNothing);
      // The bundled Maia network is not something to delete, so the section stays hidden.
      expect(find.text('MAIA NETWORKS'), findsNothing);
    },
  );

  testWidgets('offers the NNUE download for the full engine and records a finished download', (
    tester,
  ) async {
    final nnue = FakeStockfishNnueService(verified: false);
    await open(tester, nnue: nnue, enginePref: ChessEnginePref.sfLatest);

    expect(find.text('Download NNUE file'), findsOneWidget);
    expect(find.text(nnueDownloadSizeMB), findsOneWidget);

    await tester.tap(find.widgetWithText(SrsSettingsRow, 'Download NNUE file'));
    await tester.pumpAndSettle();

    expect(nnue.downloadCalls, 1);
    expect(find.text('NNUE file downloaded'), findsOneWidget);
  });

  testWidgets('deletes a downloaded NNUE file after confirming the dialog', (tester) async {
    final nnue = FakeStockfishNnueService(verified: true);
    await open(tester, nnue: nnue, enginePref: ChessEnginePref.sfLatest);

    expect(find.text('NNUE file downloaded'), findsOneWidget);

    await tester.tap(find.widgetWithText(SrsSettingsRow, 'NNUE file downloaded'));
    await tester.pumpAndSettle();

    expect(find.text('Delete the NNUE file?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(nnue.deleteCalls, 1);
    // The file is gone, so the row is the download one again.
    expect(find.text('Download NNUE file'), findsOneWidget);
    expect(find.text('NNUE file downloaded'), findsNothing);
  });

  testWidgets('offers to delete unusable NNUE files and shows downloaded Maia networks', (
    tester,
  ) async {
    final nnue = FakeStockfishNnueService(verified: false, filesOnDisk: true);
    final maia = FakeMaiaWeightsService(available: {MaiaRating.maia1900});
    await open(tester, nnue: nnue, maia: maia);

    // The leftover files are offered for deletion, with the space they free.
    expect(find.text('Delete unusable NNUE files'), findsOneWidget);

    // The downloaded network is listed by rating, without the bundled one.
    expect(find.text('MAIA NETWORKS'), findsOneWidget);
    expect(find.text('1900'), findsOneWidget);
    final sizeHelp =
        '${(MaiaRating.maia1900.expectedSize / (1024 * 1024)).toStringAsFixed(1)} MB (tap to delete)';
    expect(find.text(sizeHelp), findsOneWidget);

    await tester.tap(find.widgetWithText(SrsSettingsRow, 'Delete unusable NNUE files'));
    await tester.pumpAndSettle();

    expect(nnue.deleteCalls, 1);
    expect(find.text('Delete unusable NNUE files'), findsNothing);
  });
}
