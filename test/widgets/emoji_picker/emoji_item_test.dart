import 'package:chess_srs/src/constants.dart';
import 'package:chess_srs/src/network/http.dart';
import 'package:chess_srs/src/widgets/emoji_picker/emoji_item.dart';
import 'package:chess_srs/src/widgets/network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart' as mui;

void main() {
  group('EmojiItem', () {
    testWidgets('renders an icon button with the emoji image and triggers onTap', (tester) async {
      var taps = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            defaultClientProvider.overrideWith((ref) {
              return DefaultClient(
                MockClient((_) async => http.Response('', 404)),
                userAgent: 'test',
              );
            }),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EmojiItem(
                emoji: 'https://example.com/emoji.png',
                size: 32,
                onTap: () => taps++,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(mui.IconButton), findsOneWidget);
      expect(find.byType(HttpNetworkImageWidget), findsOneWidget);

      final button = tester.widget<mui.IconButton>(find.byType(mui.IconButton));
      expect(button.padding, EdgeInsets.zero);
      expect(button.constraints, const BoxConstraints());

      final image = tester.widget<HttpNetworkImageWidget>(find.byType(HttpNetworkImageWidget));
      expect(image.url, 'https://example.com/emoji.png');
      expect(image.width, 32);
      expect(image.height, 32);

      expect(button.onPressed, isNotNull);
      button.onPressed!();
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('uses an empty widget as the image error fallback', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            defaultClientProvider.overrideWith((ref) {
              return DefaultClient(
                MockClient((_) async => http.Response('', 404)),
                userAgent: 'test',
              );
            }),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EmojiItem(emoji: 'https://example.com/missing.png', onTap: () {}),
            ),
          ),
        ),
      );

      final image = tester.widget<HttpNetworkImageWidget>(find.byType(HttpNetworkImageWidget));
      expect(image.errorBuilder, isNotNull);

      final fallback = image.errorBuilder!(
        tester.element(find.byType(HttpNetworkImageWidget)),
        Exception('boom'),
        StackTrace.empty,
      );
      expect(fallback, kEmptyWidget);
    });
  });
}
