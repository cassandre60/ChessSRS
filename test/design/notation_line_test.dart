// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../binding.dart';

const _style = TextStyle(fontSize: 16, color: Color(0xFF000000));

Widget _wrap(Widget child) {
  return MaterialApp(
    home: SrsTheme(
      colors: SrsColors.light(SrsAccent.ultramarine),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(_wrap(child));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('SrsSan', () {
    testWidgets('piece SAN renders figurine and remainder under a full-SAN semantics label', (
      tester,
    ) async {
      await _pump(tester, const SrsSan('Nf3', style: _style));

      // The full SAN is the accessible name; the figurine plus remainder are what is shown.
      expect(
        find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Nf3'),
        findsOneWidget,
      );

      // Piece letter becomes a figurine, the remainder is rendered as text.
      final figurine = tester.widget<SrsFigurine>(find.byType(SrsFigurine));
      expect(figurine.kind, 'N');
      expect(find.text('f3'), findsOneWidget);
      // The full SAN itself is never rendered as text, or a screen reader heard "Nf3 f3".
      expect(find.text('Nf3'), findsNothing);
    });

    testWidgets('pawn SAN renders as plain text without figurine or semantics label', (
      tester,
    ) async {
      await _pump(tester, const SrsSan('e4', style: _style));

      expect(find.text('e4'), findsOneWidget);
      expect(find.byType(SrsFigurine), findsNothing);
      expect(
        find.descendant(of: find.byType(SrsSan), matching: find.byType(Semantics)),
        findsNothing,
      );
    });
  });

  group('SrsNotationLine', () {
    testWidgets('pairs moves by number and shows the blank after the last white move', (
      tester,
    ) async {
      await _pump(tester, const SrsNotationLine(moves: ['e4', 'e5', 'Nf3']));

      // Plies 0..1 form pair 1; ply 2 (white) opens pair 2 with the decision slot.
      expect(find.text('1.'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
      expect(find.text('e4'), findsOneWidget);
      expect(find.text('e5'), findsOneWidget);
      expect(find.text('f3'), findsOneWidget);
      expect(find.byType(SrsDashedBlank), findsOneWidget);
    });

    testWidgets('shows the blank on its own when it is white to move', (tester) async {
      await _pump(tester, const SrsNotationLine(moves: ['e4', 'e5']));

      expect(find.text('1.'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
      expect(find.text('e4'), findsOneWidget);
      expect(find.text('e5'), findsOneWidget);
      expect(find.byType(SrsDashedBlank), findsOneWidget);
    });

    testWidgets('fills the decision slot with the answer instead of the blank', (tester) async {
      await _pump(tester, const SrsNotationLine(moves: ['e4', 'e5'], answerSan: 'Nc6'));

      // The answer renders through SrsSan (figurine + remainder), the blank is gone.
      expect(find.text('c6'), findsOneWidget);
      expect(find.byType(SrsFigurine), findsOneWidget);
      expect(find.byType(SrsDashedBlank), findsNothing);
    });

    testWidgets('omits the decision slot entirely when showBlank is false', (tester) async {
      await _pump(tester, const SrsNotationLine(moves: ['e4'], showBlank: false));

      expect(find.byType(SrsDashedBlank), findsNothing);
      expect(find.text('1.'), findsNothing);
    });

    testWidgets('truncates long lines to the last 8 plies starting on an even ply', (tester) async {
      const moves = ['e4', 'e5', 'Nf3', 'Nc6', 'Bb5', 'a6', 'Ba4', 'Nf6', 'O-O', 'Be7'];
      await _pump(tester, const SrsNotationLine(moves: moves));

      // 10 plies with excess 2 (even): plies 2..9 remain, so the line starts on move 2
      // with a leading ellipsis and ends on move 6 with the blank.
      expect(find.textContaining('…', findRichText: true), findsOneWidget);
      expect(find.text('1.'), findsNothing);
      expect(find.text('2.'), findsOneWidget);
      expect(find.text('6.'), findsOneWidget);
      expect(find.text('e4'), findsNothing);
      expect(find.text('f3'), findsOneWidget);
      expect(find.text('e7'), findsOneWidget);
      expect(find.byType(SrsDashedBlank), findsOneWidget);
    });

    testWidgets('keeps all plies when truncation would start mid-pair', (tester) async {
      const moves = ['e4', 'e5', 'Nf3', 'Nc6', 'Bb5', 'a6', 'Ba4', 'Nf6', 'O-O'];
      await _pump(tester, const SrsNotationLine(moves: moves));

      // 9 plies with excess 1 (odd): starting on ply 1 would split pair 1, so nothing is
      // truncated and no ellipsis is shown.
      expect(find.textContaining('…', findRichText: true), findsNothing);
      expect(find.text('1.'), findsOneWidget);
      expect(find.text('e4'), findsOneWidget);
      expect(find.text('5.'), findsOneWidget);
      expect(find.byType(SrsDashedBlank), findsOneWidget);
    });
  });
}
