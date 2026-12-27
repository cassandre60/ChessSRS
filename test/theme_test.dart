import 'package:chess_srs/src/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomTheme', () {
    test('copyWith preserves values when arguments are null', () {
      const theme = CustomTheme(rowEven: Color(0xFF111111), rowOdd: Color(0xFF222222));

      final copied = theme.copyWith();

      expect(copied.rowEven, const Color(0xFF111111));
      expect(copied.rowOdd, const Color(0xFF222222));
    });

    test('copyWith overrides provided values', () {
      const theme = CustomTheme(rowEven: Color(0xFF111111), rowOdd: Color(0xFF222222));

      final copied = theme.copyWith(rowEven: const Color(0xFFAAAAAA), rowOdd: const Color(0xFFBBBBBB));

      expect(copied.rowEven, const Color(0xFFAAAAAA));
      expect(copied.rowOdd, const Color(0xFFBBBBBB));
    });

    test('lerp returns this when other is not a CustomTheme', () {
      const theme = CustomTheme(rowEven: Color(0xFF000000), rowOdd: Color(0xFFFFFFFF));

      final result = theme.lerp(null, 0.5);

      expect(identical(result, theme), isTrue);
    });

    test('lerp interpolates colors between two CustomTheme values', () {
      const a = CustomTheme(rowEven: Color(0xFF000000), rowOdd: Color(0xFFFFFFFF));
      const b = CustomTheme(rowEven: Color(0xFFFFFFFF), rowOdd: Color(0xFF000000));

      final mid = a.lerp(b, 0.5);

      expect(mid.rowEven, Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5));
      expect(mid.rowOdd, Color.lerp(const Color(0xFFFFFFFF), const Color(0xFF000000), 0.5));
    });
  });

  group('CustomThemeBuildContext.lichessTheme', () {
    testWidgets('returns the theme extension when present', (tester) async {
      const CustomTheme custom = CustomTheme(rowEven: Color(0xFF101010), rowOdd: Color(0xFF202020));
      late CustomTheme resolved;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.light(),
            extensions: [custom],
          ),
          home: Builder(
            builder: (context) {
              resolved = context.lichessTheme;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(identical(resolved, custom), isTrue);
    });

    testWidgets('falls back to color-scheme defaults when extension is absent', (tester) async {
      late CustomTheme resolved;
      late ColorScheme scheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: const ColorScheme.light()),
          home: Builder(
            builder: (context) {
              scheme = ColorScheme.of(context);
              resolved = context.lichessTheme;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved.rowEven, scheme.surfaceContainer);
      expect(resolved.rowOdd, scheme.surfaceContainerLow);
    });
  });
}
