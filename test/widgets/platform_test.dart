import 'package:chess_srs/src/widgets/platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PlatformWidget', () {
    testWidgets('uses androidBuilder on Android', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: const PlatformWidget(androidBuilder: _androidLabel, iosBuilder: _iosLabel),
        ),
      );

      expect(find.text('android'), findsOneWidget);
      expect(find.text('ios'), findsNothing);
    });

    testWidgets('uses iosBuilder on iOS', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: const PlatformWidget(androidBuilder: _androidLabel, iosBuilder: _iosLabel),
        ),
      );

      expect(find.text('ios'), findsOneWidget);
      expect(find.text('android'), findsNothing);
    });
  });

  group('PlatformShareIcon', () {
    testWidgets('shows material share icon on Android', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: const Scaffold(body: PlatformShareIcon()),
        ),
      );

      expect(find.byIcon(Icons.share), findsOneWidget);
      expect(find.byIcon(Icons.ios_share), findsNothing);
    });

    testWidgets('shows iOS share icon on iOS', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: const Scaffold(body: PlatformShareIcon()),
        ),
      );

      expect(find.byIcon(Icons.ios_share), findsOneWidget);
      expect(find.byIcon(Icons.share), findsNothing);
    });
  });

  group('PlatformAppBarLoadingIndicator', () {
    testWidgets('renders an adaptive circular progress indicator', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PlatformAppBarLoadingIndicator())),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final sizedBox = tester.widget<SizedBox>(
        find
            .ancestor(of: find.byType(CircularProgressIndicator), matching: find.byType(SizedBox))
            .first,
      );
      expect(sizedBox.height, 24);
      expect(sizedBox.width, 24);
    });
  });

  group('PlatformScaffold', () {
    testWidgets('extends body behind app bar on iOS and defaults extendBody to false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: PlatformScaffold(
            appBar: PlatformAppBar(title: const Text('Title')),
            body: const Text('body'),
          ),
        ),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.extendBodyBehindAppBar, isTrue);
      expect(scaffold.extendBody, isFalse);
    });

    testWidgets('does not extend behind app bar on Android and respects extendBody', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: PlatformScaffold(
            appBar: PlatformAppBar(title: const Text('Title')),
            body: const Text('body'),
            extendBody: true,
          ),
        ),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.extendBodyBehindAppBar, isFalse);
      expect(scaffold.extendBody, isTrue);
    });
  });

  group('PlatformAppBar', () {
    testWidgets('builds an AppBar without blur on Android', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: PlatformScaffold(
            appBar: PlatformAppBar(title: const Text('Title')),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('wraps AppBar in a blur on iOS', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: PlatformScaffold(
            appBar: PlatformAppBar(title: const Text('Title')),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
      expect(
        find.ancestor(of: find.byType(AppBar), matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: find.byType(BackdropFilter), matching: find.byType(ClipRect)),
        findsOneWidget,
      );
    });
  });
}

Widget _androidLabel(BuildContext context) => const Text('android');
Widget _iosLabel(BuildContext context) => const Text('ios');
