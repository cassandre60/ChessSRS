import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/widgets/yes_no_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({required VoidCallback onYes, required VoidCallback onNo}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: YesNoDialog(
        title: const Text('Confirm'),
        content: const Text('Are you sure?'),
        onYes: onYes,
        onNo: onNo,
      ),
    ),
  );
}

void main() {
  group('YesNoDialog', () {
    testWidgets('renders title, content, and yes/no actions', (tester) async {
      await tester.pumpWidget(_app(onYes: () {}, onNo: () {}));

      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);
    });

    testWidgets('tapping No calls onNo only', (tester) async {
      var yes = 0;
      var no = 0;

      await tester.pumpWidget(_app(onYes: () => yes++, onNo: () => no++));
      await tester.tap(find.text('No'));
      await tester.pump();

      expect(no, 1);
      expect(yes, 0);
    });

    testWidgets('tapping Yes calls onYes only', (tester) async {
      var yes = 0;
      var no = 0;

      await tester.pumpWidget(_app(onYes: () => yes++, onNo: () => no++));
      await tester.tap(find.text('Yes'));
      await tester.pump();

      expect(yes, 1);
      expect(no, 0);
    });
  });
}
