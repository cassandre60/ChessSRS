import 'dart:convert';
import 'dart:io' as io;

import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/common/speed.dart';
import 'package:chess_srs/src/model/common/time_increment.dart';
import 'package:chess_srs/src/model/game/game.dart';
import 'package:chess_srs/src/model/game/game_status.dart';
import 'package:chess_srs/src/model/game/offline_computer_game.dart';
import 'package:chess_srs/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_container.dart';

OfflineComputerGame _makeGame({String id = 'test-game', int ply = 0}) {
  const initial = Chess.initial;
  final steps = <GameStep>[const GameStep(position: initial)];
  Position current = initial;
  final moves = ['e2e4', 'e7e5', 'g1f3', 'b8c6'];
  for (var i = 0; i < ply && i < moves.length; i++) {
    final move = Move.parse(moves[i])!;
    final (next, san) = current.makeSanUnchecked(move);
    steps.add(GameStep(position: next, sanMove: SanMove(san, move)));
    current = next;
  }
  return OfflineComputerGame(
    id: StringId(id),
    steps: steps.lock,
    meta: GameMeta(
      createdAt: DateTime.utc(2026, 1, 1),
      rated: false,
      variant: Variant.standard,
      speed: Speed.classical,
      perf: Perf.classical,
    ),
    initialFen: null,
    status: GameStatus.started,
    playerSide: Side.white,
    opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OfflineComputerGameStorage', () {
    late io.Directory tempDir;

    setUp(() async {
      tempDir = await io.Directory.systemTemp.createTemp('offline_computer_storage_test_');
      // path_provider uses this method channel on most platforms.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationSupportDirectory' ||
              methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getApplicationCacheDirectory') {
            return tempDir.path;
          }
          return null;
        },
      );
      // path_provider 2.x may also use the platform-interface channel.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider_macos'),
        (MethodCall methodCall) async => tempDir.path,
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider_linux'),
        (MethodCall methodCall) async => tempDir.path,
      );
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider_macos'),
        null,
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider_linux'),
        null,
      );
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    test('fetchGame returns null when no save file exists', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      final result = await storage.fetchGame();

      expect(result, isNull);
    });

    test('save then fetchGame round-trips the game and time controls', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      final saved = SavedOfflineComputerGame(
        game: _makeGame(id: 'roundtrip', ply: 2),
        timeIncrement: const TimeIncrement(300, 2),
        whiteTimeLeft: const Duration(minutes: 4, seconds: 30),
        blackTimeLeft: const Duration(minutes: 4, seconds: 55),
      );

      await storage.save(saved);
      final loaded = await storage.fetchGame();

      expect(loaded, isNotNull);
      expect(loaded!.game.id.value, 'roundtrip');
      expect(loaded.game.steps.length, 3); // initial + 2 plies
      expect(loaded.game.playerSide, Side.white);
      expect(loaded.timeIncrement, const TimeIncrement(300, 2));
      expect(loaded.whiteTimeLeft, const Duration(minutes: 4, seconds: 30));
      expect(loaded.blackTimeLeft, const Duration(minutes: 4, seconds: 55));
    });

    test('save overwrites previous save atomically (last write wins)', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      await storage.save(SavedOfflineComputerGame(game: _makeGame(id: 'first')));
      await storage.save(SavedOfflineComputerGame(game: _makeGame(id: 'second')));
      final loaded = await storage.fetchGame();

      expect(loaded, isNotNull);
      expect(loaded!.game.id.value, 'second');
      // temp file should not linger after a successful rename
      expect(io.File('${tempDir.path}/$kOfflineComputerGameFileName.tmp').existsSync(), isFalse);
    });

    test('fetchGame returns null when saved file contains invalid JSON', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      final file = io.File('${tempDir.path}/$kOfflineComputerGameFileName');
      await file.writeAsString('not json');

      final result = await storage.fetchGame();

      expect(result, isNull);
    });

    test('fetchGame returns null when saved JSON is not an object', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      final file = io.File('${tempDir.path}/$kOfflineComputerGameFileName');
      await file.writeAsString(jsonEncode(['not', 'an', 'object']));

      final result = await storage.fetchGame();

      expect(result, isNull);
    });

    test('concurrent saves serialize and preserve the last completed save', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final storage = container.read(offlineComputerGameStorageProvider);

      // Fire overlapping saves; the storage queues them behind _saveChain.
      final saves = <Future<void>>[];
      for (var i = 0; i < 5; i++) {
        saves.add(storage.save(SavedOfflineComputerGame(game: _makeGame(id: 'game-$i'))));
      }
      await Future.wait(saves);

      final loaded = await storage.fetchGame();
      expect(loaded, isNotNull);
      // Last save in the awaited batch wins.
      expect(loaded!.game.id.value, 'game-4');
      expect(io.File('${tempDir.path}/$kOfflineComputerGameFileName.tmp').existsSync(), isFalse);
    });
  });
}
