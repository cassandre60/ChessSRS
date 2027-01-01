import 'package:chess_srs/src/model/engine/weights_service.dart';
import 'package:chess_srs/src/view/settings/engine_settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../binding.dart';
import '../../test_provider_scope.dart';

class MockStockfishNnueService extends Mock implements StockfishNnueService {}

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('EngineSettingsScreen', () {
    late MockStockfishNnueService mockNnueService;
    late ValueNotifier<double> downloadProgress;

    setUp(() {
      mockNnueService = MockStockfishNnueService();
      downloadProgress = ValueNotifier<double>(0.0);
      when(() => mockNnueService.nnueDownloadProgress).thenReturn(downloadProgress);
      when(() => mockNnueService.checkNNUEFile()).thenAnswer((_) async => false);
      when(() => mockNnueService.hasNNUEFilesOnDisk()).thenAnswer((_) async => false);
    });

    tearDown(() {
      downloadProgress.dispose();
    });

    testWidgets('renders engine settings with default engine selection', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EngineSettingsScreen(),
        overrides: {
          stockfishNnueServiceProvider: stockfishNnueServiceProvider.overrideWith(
            (_) => mockNnueService,
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Chess engine'), findsOneWidget);
      expect(find.text('Engine'), findsOneWidget);
    });
  });
}
