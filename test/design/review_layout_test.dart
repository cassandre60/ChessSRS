// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
// SPEC coverage: INV-061, INV-062.

import 'package:chess_srs/src/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../binding.dart';

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MaterialApp(
    home: SrsTheme(
      colors: SrsColors.light(SrsAccent.ultramarine),
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('SrsReviewLayout', () {
    testWidgets('uses wide layout and passes wide sizing to builders', (tester) async {
      const box = Size(1000, 700);
      await _setSurface(tester, box);
      late bool wideSeen;
      late double boardSizeSeen;
      late double appWidthSeen;

      await tester.pumpWidget(
        _wrap(
          SrsReviewLayout(
            topBar: const Text('top'),
            whiteAtBottom: true,
            board: (context, size, wide) {
              wideSeen = wide;
              boardSizeSeen = size;
              return SizedBox(width: size, height: size, child: const Text('board'));
            },
            side: (context, wide, appWidth) {
              appWidthSeen = appWidth;
              return Text('side wide=$wide');
            },
          ),
          size: box,
        ),
      );

      expect(find.text('top'), findsOneWidget);
      expect(find.text('board'), findsOneWidget);
      expect(find.text('side wide=true'), findsOneWidget);
      expect(wideSeen, isTrue);
      expect(appWidthSeen, box.width);
      expect(
        boardSizeSeen,
        SrsLayout.boardSize(Size(box.width, box.height - SrsLayout.topbarWide)),
      );

      // Wide top bar uses the wide fixed height.
      final topBarSizedBox = tester.widget<SizedBox>(
        find.ancestor(of: find.text('top'), matching: find.byType(SizedBox)).first,
      );
      expect(topBarSizedBox.height, SrsLayout.topbarWide);
    });

    testWidgets('uses narrow layout and passes narrow sizing to builders', (tester) async {
      const box = Size(390, 700);
      await _setSurface(tester, box);
      late bool wideSeen;
      late double boardSizeSeen;
      late double appWidthSeen;

      await tester.pumpWidget(
        _wrap(
          SrsReviewLayout(
            topBar: const Text('top'),
            whiteAtBottom: false,
            board: (context, size, wide) {
              wideSeen = wide;
              boardSizeSeen = size;
              return SizedBox(width: size, height: size, child: const Text('board'));
            },
            side: (context, wide, appWidth) {
              appWidthSeen = appWidth;
              return Text('side wide=$wide');
            },
          ),
          size: box,
        ),
      );

      expect(find.text('side wide=false'), findsOneWidget);
      expect(wideSeen, isFalse);
      expect(appWidthSeen, box.width);
      expect(
        boardSizeSeen,
        SrsLayout.boardSize(Size(box.width, box.height - SrsLayout.topbarNarrow)),
      );

      final topBarSizedBox = tester.widget<SizedBox>(
        find.ancestor(of: find.text('top'), matching: find.byType(SizedBox)).first,
      );
      expect(topBarSizedBox.height, SrsLayout.topbarNarrow);
    });

    testWidgets('renders board inside coordinate frame with requested orientation', (tester) async {
      const box = Size(1000, 700);
      await _setSurface(tester, box);
      await tester.pumpWidget(
        _wrap(
          SrsReviewLayout(
            topBar: const SizedBox.shrink(),
            whiteAtBottom: false,
            board: (context, size, wide) => SizedBox(width: size, height: size),
            side: (context, wide, appWidth) => const SizedBox.shrink(),
          ),
          size: const Size(1000, 700),
        ),
      );

      final frame = tester.widget<SrsBoardWithCoordinates>(find.byType(SrsBoardWithCoordinates));
      expect(frame.whiteAtBottom, isFalse);
      expect(frame.outside, isTrue);
    });
  });

  group('SrsReviewSide', () {
    testWidgets('renders meta, slot, actions and a ruled action footer', (tester) async {
      const box = Size(500, 700);
      await _setSurface(tester, box);
      await tester.pumpWidget(
        _wrap(
          const SrsReviewSide(
            wide: true,
            lineFontSize: 16,
            meta: Text('meta'),
            line: Text('line'),
            slot: Text('slot'),
            actions: Text('actions'),
          ),
          size: const Size(500, 700),
        ),
      );

      expect(find.text('meta'), findsOneWidget);
      expect(find.text('line'), findsOneWidget);
      expect(find.text('slot'), findsOneWidget);
      expect(find.text('actions'), findsOneWidget);

      // Actions region keeps the minimum 56px touch/structure height.
      final actionBoxes = tester
          .widgetList<ConstrainedBox>(find.byType(ConstrainedBox))
          .where((b) => b.constraints.minHeight == 56);
      expect(actionBoxes, hasLength(1));

      // The side is a surface card with a footer rule above actions.
      final containers = tester.widgetList<Container>(find.byType(Container)).toList();
      final hasFooterRule = containers.any((c) {
        final d = c.decoration;
        return d is BoxDecoration && d.border is Border && (d.border! as Border).top.width == 1.0;
      });
      expect(hasFooterRule, isTrue);
    });

    testWidgets('uses bottom fade in narrow layout and plain scroll in wide layout', (
      tester,
    ) async {
      Future<void> pumpSide({required bool wide}) async {
        const box = Size(500, 700);
        await _setSurface(tester, box);
        await tester.pumpWidget(
          _wrap(
            SrsReviewSide(
              wide: wide,
              lineFontSize: 16,
              meta: const Text('meta'),
              line: const Text('line'),
              slot: const Text('slot'),
              actions: const Text('actions'),
            ),
            size: const Size(500, 700),
          ),
        );
      }

      await pumpSide(wide: false);
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      await pumpSide(wide: true);
      expect(find.byType(ShaderMask), findsNothing);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
