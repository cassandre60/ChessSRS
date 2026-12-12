import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/widgets/platform_alert_dialog.dart';
import 'package:chess_srs/src/widgets/yes_no_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('YesNoDialog', () {
    testWidgets('renders title, content, and localized actions', (tester) async {
      var yesPressed = 0;
      var noPressed = 0;

      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return YesNoDialog(
                title: const Text('Confirm'),
                content: const Text('Delete this item?'),
                onYes: () => yesPressed++,
                onNo: () => noPressed++,
              );
            },
          ),
        ),
      );

      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Delete this item?'), findsOneWidget);
      expect(find.byType(PlatformDialogAction), findsNWidgets(2));
      expect(find.text(l10n.no), findsOneWidget);
      expect(find.text(l10n.yes), findsOneWidget);
      expect(yesPressed, 0);
      expect(noPressed, 0);
    });

    testWidgets('invokes onNo and onYes callbacks', (tester) async {
      var yesPressed = 0;
      var noPressed = 0;
      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return YesNoDialog(
                title: const Text('Confirm'),
                content: const Text('Proceed?'),
                onYes: () => yesPressed++,
                onNo: () => noPressed++,
              );
            },
          ),
        ),
      );

      await tester.tap(find.text(l10n.no));
      await tester.pump();
      expect(noPressed, 1);
      expect(yesPressed, 0);

      await tester.tap(find.text(l10n.yes));
      await tester.pump();
      expect(yesPressed, 1);
      expect(noPressed, 1);
    });
  });
}
