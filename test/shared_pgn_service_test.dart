import 'package:chess_srs/src/shared_pgn_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SharedPgnService', () {
    test('start is a no-op on unsupported platforms', () async {
      final saved = debugDefaultTargetPlatformOverride;
      addTearDown(() => debugDefaultTargetPlatformOverride = saved);
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final service = container.read(sharedPgnServiceProvider);

      await expectLater(service.start(), completes);
    });

    test('dispose is safe before start', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final service = container.read(sharedPgnServiceProvider);

      expect(service.dispose, returnsNormally);
    });
  });
}
