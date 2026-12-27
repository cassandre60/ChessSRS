import 'dart:typed_data';

import 'package:chess_srs/src/network/http.dart';
import 'package:chess_srs/src/utils/http_network_image.dart';
import 'package:chess_srs/src/widgets/network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 1x1 transparent PNG.
final Uint8List _kTransparentPng = Uint8List.fromList(const <int>[
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  10,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  0,
  1,
  0,
  0,
  5,
  0,
  1,
  13,
  10,
  45,
  180,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
]);

DefaultClient _fakeClient() {
  return DefaultClient(
    MockClient((_) async => http.Response.bytes(_kTransparentPng, 200)),
    userAgent: 'test',
  );
}

void main() {
  group('HttpNetworkImageWidget', () {
    testWidgets('renders an Image with the configured http client and forwards properties', (
      tester,
    ) async {
      final client = _fakeClient();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [defaultClientProvider.overrideWithValue(client)],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: HttpNetworkImageWidget(
              'https://example.com/pic.png',
              width: 42,
              fit: BoxFit.cover,
              errorBuilder: _errorBuilder,
            ),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.width, 42);
      expect(image.fit, BoxFit.cover);
      expect(image.errorBuilder, same(_errorBuilder));

      final provider = image.image;
      expect(provider, isA<HttpNetworkImage>());
      final httpProvider = provider as HttpNetworkImage;
      expect(httpProvider.url, 'https://example.com/pic.png');
    });

    testWidgets('wraps provider in ResizeImage when cache dimensions are provided', (tester) async {
      final client = _fakeClient();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [defaultClientProvider.overrideWithValue(client)],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: HttpNetworkImageWidget(
              'https://example.com/avatar.png',
              cacheWidth: 64,
              cacheHeight: 64,
            ),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<ResizeImage>());

      final resized = image.image as ResizeImage;
      expect(resized.width, 64);
      expect(resized.height, 64);
      expect(resized.imageProvider, isA<HttpNetworkImage>());
      final inner = resized.imageProvider as HttpNetworkImage;
      expect(inner.url, 'https://example.com/avatar.png');
    });

    testWidgets('uses the unwrapped HttpNetworkImage when no cache dimensions are set', (
      tester,
    ) async {
      final client = _fakeClient();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [defaultClientProvider.overrideWithValue(client)],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: HttpNetworkImageWidget('https://example.com/plain.png'),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<HttpNetworkImage>());
      expect(image.image, isNot(isA<ResizeImage>()));
    });
  });
}

Widget _errorBuilder(BuildContext context, Object error, StackTrace? stackTrace) {
  return const SizedBox.shrink();
}
