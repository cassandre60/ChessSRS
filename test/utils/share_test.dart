import 'package:chess_srs/src/utils/share.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  group('launchShareDialog', () {
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            return null;
          }
          if (methodCall.method == 'Clipboard.getData') {
            return <String, Object?>{'text': null};
          }
          return null;
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    testWidgets('copies text to clipboard in test env and reports success', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      String? copied;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<dynamic, dynamic>;
            copied = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      final result = await launchShareDialog(
        capturedContext,
        ShareParams(text: 'https://lichess.org/abcd1234'),
      );

      expect(result.status, ShareResultStatus.success);
      expect(result.raw, 'Copied to clipboard');
      expect(copied, 'https://lichess.org/abcd1234');
    });

    testWidgets('falls back to uri text when text is absent', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      String? copied;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<dynamic, dynamic>;
            copied = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      final uri = Uri.parse('https://lichess.org/study/abc123');
      final result = await launchShareDialog(capturedContext, ShareParams(uri: uri));

      expect(result.status, ShareResultStatus.success);
      expect(result.raw, 'Copied to clipboard');
      expect(copied, uri.toString());
    });

    testWidgets('reports unavailable when there is nothing to copy', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // No text and no uri: the test/desktop branch has nothing to copy,
      // so it falls through to SharePlus.instance.share (which throws in
      // a test without a platform channel). The catch path then finds no
      // fallback text and returns unavailable.
      final result = await launchShareDialog(capturedContext, ShareParams());

      expect(result.status, ShareResultStatus.unavailable);
    });
  });
}
