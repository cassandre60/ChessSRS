import 'package:auto_size_text/auto_size_text.dart';
import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/widgets/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppBarTitleText', () {
    testWidgets('renders text with AutoSizeText defaults', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: PreferredSize(preferredSize: Size.fromHeight(56), child: SizedBox()),
            body: AppBarTitleText('Puzzle Storm'),
          ),
        ),
      );

      expect(find.text('Puzzle Storm'), findsOneWidget);

      final autoSize = tester.widget<AutoSizeText>(find.byType(AutoSizeText));
      expect(autoSize.maxLines, 1);
      expect(autoSize.minFontSize, 15.0);
      expect(autoSize.overflow, TextOverflow.ellipsis);
    });

    testWidgets('respects maxLines and uses tighter style for two lines', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AppBarTitleText('A very long title', maxLines: 2))),
      );

      final autoSize = tester.widget<AutoSizeText>(find.byType(AutoSizeText));
      expect(autoSize.maxLines, 2);
      expect(autoSize.style?.height, 1);
      expect(autoSize.maxFontSize, 18);
    });
  });

  group('LichessMessage', () {
    testWidgets('renders the localized Lichess message as rich text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: LichessMessage()),
        ),
      );

      expect(find.byType(MergeSemantics), findsOneWidget);
      expect(find.byType(Text), findsOneWidget);

      final text = tester.widget<Text>(find.byType(Text));
      final plain = text.textSpan?.toPlainText() ?? text.data ?? '';
      expect(plain, contains('Lichess'));
      // The localized string highlights the "really" word as a link span.
      expect(plain.toLowerCase(), contains('really'));
    });
  });

  group('OpenInNewIcon', () {
    testWidgets('renders the open-in-new icon at the expected size', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: OpenInNewIcon())));

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, Icons.open_in_new);
      expect(icon.size, 18);
    });
  });
}
