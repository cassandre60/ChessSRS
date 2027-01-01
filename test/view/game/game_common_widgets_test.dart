import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/view/game/game_common_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GameBookmarkContextMenuAction', () {
    testWidgets('shows bookmark label when not bookmarked', (tester) async {
      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return Material(
                child: GameBookmarkContextMenuAction(
                  id: const GameId('abcd1234'),
                  bookmarked: false,
                  onToggleBookmark: () async {},
                ),
              );
            },
          ),
        ),
      );

      expect(find.text(l10n.bookmarkThisGame), findsOneWidget);
      expect(find.text(l10n.mobileRemoveBookmark), findsNothing);
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
    });

    testWidgets('toggles bookmark label after successful callback', (tester) async {
      late AppLocalizations l10n;
      var toggles = 0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return Material(
                child: GameBookmarkContextMenuAction(
                  id: const GameId('abcd1234'),
                  bookmarked: true,
                  onToggleBookmark: () async {
                    toggles++;
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(find.text(l10n.mobileRemoveBookmark), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_remove_outlined), findsOneWidget);

      await tester.tap(find.text(l10n.mobileRemoveBookmark));
      await tester.pump();
      await tester.pump();

      expect(toggles, 1);
      expect(find.text(l10n.bookmarkThisGame), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
    });
  });
}
