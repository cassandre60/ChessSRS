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

  group('SrsBoardBackground', () {
    testWidgets('renders a repaint-bounded square CustomPaint at requested size', (tester) async {
      await tester.pumpWidget(_wrap(const SrsBoardBackground(size: 320)));
      await tester.pump();

      expect(find.byType(SrsBoardBackground), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);

      final paintFinder = find.descendant(
        of: find.byType(SrsBoardBackground),
        matching: find.byType(CustomPaint),
      );
      expect(paintFinder, findsOneWidget);
      final paint = tester.widget<CustomPaint>(paintFinder);
      expect(paint.size, const Size.square(320));
      expect(paint.painter, isA<SrsBoardBackgroundPainter>());
    });

    testWidgets('honors frame flag in painter', (tester) async {
      await tester.pumpWidget(_wrap(const SrsBoardBackground(size: 200, frame: false)));
      await tester.pump();

      final paint = tester.widget<CustomPaint>(
        find.descendant(of: find.byType(SrsBoardBackground), matching: find.byType(CustomPaint)),
      );
      final painter = paint.painter! as SrsBoardBackgroundPainter;
      expect(painter.frame, isFalse);
    });
  });

  group('SrsBoardWithCoordinates', () {
    const boardKey = Key('board');

    testWidgets('outside mode renders board and white-at-bottom coordinates', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SrsBoardWithCoordinates(
            size: 320,
            board: SizedBox.square(dimension: 320, key: boardKey),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(boardKey), findsOneWidget);
      // Files a-h along the bottom.
      for (final file in SrsCoordinates.files) {
        expect(find.text(file), findsOneWidget);
      }
      // Ranks 1-8 along the side.
      for (var rank = 1; rank <= 8; rank++) {
        expect(find.text('$rank'), findsOneWidget);
      }

      // White at bottom: rank 8 is at the top row, rank 1 at bottom.
      final rank8 = tester.getTopLeft(find.text('8'));
      final rank1 = tester.getTopLeft(find.text('1'));
      expect(rank8.dy, lessThan(rank1.dy));

      // Files left-to-right: a then h.
      final fileA = tester.getTopLeft(find.text('a'));
      final fileH = tester.getTopLeft(find.text('h'));
      expect(fileA.dx, lessThan(fileH.dx));
    });

    testWidgets('outside mode flips coordinates when black is at bottom', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SrsBoardWithCoordinates(
            size: 320,
            whiteAtBottom: false,
            board: SizedBox.square(dimension: 320, key: boardKey),
          ),
        ),
      );
      await tester.pump();

      // Ranks flipped: rank 1 is at the top row, rank 8 at bottom.
      final rank1 = tester.getTopLeft(find.text('1'));
      final rank8 = tester.getTopLeft(find.text('8'));
      expect(rank1.dy, lessThan(rank8.dy));

      // Files flipped: h then a.
      final fileH = tester.getTopLeft(find.text('h'));
      final fileA = tester.getTopLeft(find.text('a'));
      expect(fileH.dx, lessThan(fileA.dx));
    });

    testWidgets('inside mode overlays coordinates on the board', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SrsBoardWithCoordinates(
            size: 320,
            outside: false,
            board: SizedBox.square(dimension: 320, key: boardKey),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(boardKey), findsOneWidget);
      for (final file in SrsCoordinates.files) {
        expect(find.text(file), findsOneWidget);
      }
      for (var rank = 1; rank <= 8; rank++) {
        expect(find.text('$rank'), findsOneWidget);
      }

      // Inside mode keeps the board-sized footprint (no gutter).
      final box = tester.getSize(find.byType(SrsBoardWithCoordinates));
      expect(box.width, 320);
      expect(box.height, 320);
    });
  });
}
