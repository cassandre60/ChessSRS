import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/widgets/variant_app_bar_title.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('VariantAppBarTitle', () {
    testWidgets('shows title without icon for standard variant', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VariantAppBarTitle(variant: Variant.standard, title: 'Standard game'),
          ),
        ),
      );

      expect(find.text('Standard game'), findsOneWidget);
      expect(find.byIcon(Variant.standard.icon), findsNothing);
    });

    testWidgets('shows title without icon for fromPosition variant', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VariantAppBarTitle(variant: Variant.fromPosition, title: 'Custom position'),
          ),
        ),
      );

      expect(find.text('Custom position'), findsOneWidget);
      expect(find.byIcon(Variant.fromPosition.icon), findsNothing);
    });

    testWidgets('shows icon and title for non-excluded variants', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VariantAppBarTitle(variant: Variant.chess960, title: 'Chess960'),
          ),
        ),
      );

      expect(find.text('Chess960'), findsOneWidget);
      expect(find.byIcon(Variant.chess960.icon), findsOneWidget);
    });
  });

  group('VariantLabel', () {
    testWidgets('shows variant icon, label, and description', (tester) async {
      late AppLocalizations l10n;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const Scaffold(body: VariantLabel(Variant.atomic));
            },
          ),
        ),
      );

      expect(find.byIcon(Variant.atomic.icon), findsOneWidget);
      expect(find.textContaining(Variant.atomic.label(l10n)), findsOneWidget);
      expect(find.text(Variant.atomic.description(l10n)), findsOneWidget);
    });
  });
}
