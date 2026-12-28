// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:chess_srs/src/utils/system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('mobile.lichess.org/system');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('System.getTotalRam', () {
    test('returns the value reported by the platform channel', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getTotalRam');
        return 8192;
      });

      expect(await System.instance.getTotalRam(), 8192);
    });

    test(
      'returns null when the platform channel throws a PlatformException',
      () async {
        messenger.setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'unavailable', message: 'nope');
        });

        expect(await System.instance.getTotalRam(), isNull);
      },
    );

    test('returns null when the platform channel is missing', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw MissingPluginException('no implementation');
      });

      expect(await System.instance.getTotalRam(), isNull);
    });
  });

  group('System Android-only methods on non-Android hosts', () {
    test('getDefaultBrowser returns null', () async {
      expect(await System.instance.getDefaultBrowser(), isNull);
    });

    test('canRequestPackageInstalls returns false', () async {
      expect(await System.instance.canRequestPackageInstalls(), isFalse);
    });

    test('openInstallPermissionSettings returns false', () async {
      expect(await System.instance.openInstallPermissionSettings(), isFalse);
    });

    test('installApk returns false', () async {
      expect(await System.instance.installApk('/tmp/fake.apk'), isFalse);
    });

    test('clearUserData throws UnimplementedError', () {
      expect(System.instance.clearUserData, throwsUnimplementedError);
    });
  });
}
