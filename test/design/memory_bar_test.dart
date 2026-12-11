// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../binding.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) {
  final colors = SrsColors.forBrightness(brightness, SrsAccent.ultramarine);
  return MaterialApp(
    home: Scaffold(
      body: SrsTheme(
        colors: colors,
        child: Center(child: child),
      ),
    ),
  );
}

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('SrsMemoryBar', () {
    testWidgets('empty state renders outlined slot with no-positions semantics', (tester) async {
      await tester.pumpWidget(
        _wrap(const SrsMemoryBar(retained: 0, learning: 0, fresh: 0, width: 120)),
      );

      expect(find.bySemanticsLabel('no positions'), findsOneWidget);
      expect(find.byType(Row), findsNothing);

      final box = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(SrsMemoryBar), matching: find.byType(DecoratedBox)),
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      expect(decoration.color, isNull);
    });

    testWidgets('reports retained/learning/fresh counts in semantics', (tester) async {
      await tester.pumpWidget(
        _wrap(const SrsMemoryBar(retained: 3, learning: 2, fresh: 5, width: 120)),
      );

      expect(find.bySemanticsLabel('3 retained, 2 learning, 5 new'), findsOneWidget);
      expect(find.bySemanticsLabel('no positions'), findsNothing);
    });

    testWidgets('renders solid retained, hatched learning, and outlined fresh segments', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const SrsMemoryBar(retained: 2, learning: 1, fresh: 4, width: 120)),
      );

      expect(find.byType(Row), findsOneWidget);
      // Learning segment paints a hatch (CustomPaint with HatchPainter).
      expect(
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .where((w) => w.painter is HatchPainter),
        hasLength(1),
      );

      // Three segments => two gaps of the default width (2).
      final row = tester.widget<Row>(find.byType(Row));
      final gapCount = row.children.whereType<SizedBox>().where((s) => s.width == 2).length;
      expect(gapCount, 2);

      // Flex proportions match the inputs.
      final expanded = row.children.whereType<Expanded>().toList();
      expect(expanded.map((e) => e.flex), [2, 1, 4]);
    });

    testWidgets('omits absent segments and gaps', (tester) async {
      await tester.pumpWidget(
        _wrap(const SrsMemoryBar(retained: 5, learning: 0, fresh: 0, width: 120)),
      );

      expect(find.bySemanticsLabel('5 retained, 0 learning, 0 new'), findsOneWidget);
      final row = tester.widget<Row>(find.byType(Row));
      final expanded = row.children.whereType<Expanded>().toList();
      expect(expanded.map((e) => e.flex), [5]);
      final gapCount = row.children.whereType<SizedBox>().where((s) => s.width == 2).length;
      expect(gapCount, 0);
      expect(
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .where((w) => w.painter is HatchPainter),
        isEmpty,
      );
    });

    testWidgets('renders only fresh segment as outlined without fill', (tester) async {
      await tester.pumpWidget(
        _wrap(const SrsMemoryBar(retained: 0, learning: 0, fresh: 7, width: 120)),
      );

      final row = tester.widget<Row>(find.byType(Row));
      final expanded = row.children.whereType<Expanded>().toList();
      expect(expanded.single.flex, 7);

      final decorated = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: find.byType(SrsMemoryBar), matching: find.byType(DecoratedBox)),
          )
          .toList();
      // The fresh segment is an outlined box with no fill color.
      final freshBox = decorated
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((d) => d.border != null && d.color == null);
      expect(freshBox.border, isNotNull);
    });

    testWidgets('respects custom height and gap', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SrsMemoryBar(retained: 1, learning: 1, fresh: 1, height: 9, gap: 4, width: 120),
        ),
      );

      final sized = tester.widget<SizedBox>(
        find.ancestor(of: find.byType(Row), matching: find.byType(SizedBox)).first,
      );
      expect(sized.height, 9);

      final row = tester.widget<Row>(find.byType(Row));
      final gaps = row.children.whereType<SizedBox>().where((s) => s.width == 4).length;
      expect(gaps, 2);
    });
  });
}
