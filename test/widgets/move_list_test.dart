import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/account/account_preferences.dart';
import 'package:chess_srs/src/widgets/move_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const List<List<MapEntry<int, String>>> _slicedMoves = [
  [MapEntry(0, 'e4'), MapEntry(1, 'e5')],
  [MapEntry(2, 'Nf3'), MapEntry(3, 'Nc6')],
];

Widget _app(Widget child, {PieceNotation notation = PieceNotation.letter}) {
  return ProviderScope(
    key: ValueKey(notation),
    overrides: [pieceNotationProvider.overrideWith((ref) => Future.value(notation))],
    child: MaterialApp(
      home: SrsTheme(
        colors: SrsColors.forBrightness(Brightness.light, kSrsDefaultAccent),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  group('MoveList inline', () {
    testWidgets('renders move counts and horizontally scrollable moves', (tester) async {
      final decoration = BoxDecoration(color: Colors.grey.shade200);

      await tester.pumpWidget(
        _app(
          MoveList(
            type: MoveListType.inline,
            slicedMoves: _slicedMoves,
            currentMoveIndex: 0,
            inlineDecoration: decoration,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1.'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
      for (final san in ['e4', 'e5', 'Nf3', 'Nc6']) {
        expect(find.text(san), findsOneWidget);
      }

      final container = tester.widget<Container>(
        find.descendant(of: find.byType(MoveList), matching: find.byType(Container)).first,
      );
      expect(container.constraints?.maxHeight, 40);
      expect(container.decoration, decoration);
      final scroll = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scroll.scrollDirection, Axis.horizontal);
    });

    testWidgets('highlights the move whose index equals currentMoveIndex minus one', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const MoveList(type: MoveListType.inline, slicedMoves: _slicedMoves, currentMoveIndex: 3),
        ),
      );
      await tester.pumpAndSettle();

      InlineMoveItem item(String san) => tester.widget<InlineMoveItem>(
        find.ancestor(of: find.text(san), matching: find.byType(InlineMoveItem)).first,
      );

      expect(item('e4').current, isNot(true));
      expect(item('e5').current, isNot(true));
      expect(item('Nf3').current, true);
      expect(item('Nc6').current, isNot(true));

      final colors = SrsColors.forBrightness(Brightness.light, kSrsDefaultAccent);
      final currentStyle = tester.widget<Text>(find.text('Nf3')).style;
      final otherStyle = tester.widget<Text>(find.text('e4')).style;
      expect(currentStyle?.color, colors.accent);
      expect(otherStyle?.color, colors.ink);
    });

    testWidgets('taps dispatch move key plus one and default color overrides apply', (
      tester,
    ) async {
      final tapped = <int>[];

      await tester.pumpWidget(
        _app(
          MoveList(
            type: MoveListType.inline,
            slicedMoves: _slicedMoves,
            currentMoveIndex: 0,
            inlineColor: Colors.red,
            onSelectMove: tapped.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('e5'));
      await tester.tap(find.text('Nf3'));
      await tester.pump();

      expect(tapped, [2, 3]);
      expect(tester.widget<Text>(find.text('e4')).style?.color, Colors.red);
      // Current highlight takes precedence over the inline color override.
      await tester.pumpWidget(
        _app(
          const MoveList(
            type: MoveListType.inline,
            slicedMoves: _slicedMoves,
            currentMoveIndex: 1,
            inlineColor: Colors.red,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = SrsColors.forBrightness(Brightness.light, kSrsDefaultAccent);
      expect(tester.widget<Text>(find.text('e4')).style?.color, colors.accent);
    });

    testWidgets('uses symbol or letter font from pieceNotationProvider', (tester) async {
      await tester.pumpWidget(
        _app(
          const MoveList(type: MoveListType.inline, slicedMoves: _slicedMoves, currentMoveIndex: 0),
          notation: PieceNotation.symbol,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.text('e4')).style?.fontFamily, 'ChessFont');

      await tester.pumpWidget(
        _app(
          const MoveList(type: MoveListType.inline, slicedMoves: _slicedMoves, currentMoveIndex: 0),
          notation: PieceNotation.letter,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.text('e4')).style?.fontFamily, SrsText.ui);
    });

    testWidgets('omits tap handling when onSelectMove is null', (tester) async {
      await tester.pumpWidget(
        _app(
          const MoveList(type: MoveListType.inline, slicedMoves: _slicedMoves, currentMoveIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      final gesture = tester.widget<GestureDetector>(
        find.ancestor(of: find.text('e4'), matching: find.byType(GestureDetector)).first,
      );
      expect(gesture.onTap, isNull);
    });
  });

  group('MoveList stacked', () {
    testWidgets('renders counts and expanded move items with current highlight', (tester) async {
      await tester.pumpWidget(
        _app(
          const MoveList(
            type: MoveListType.stacked,
            slicedMoves: _slicedMoves,
            currentMoveIndex: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StackedMoveCount), findsNWidgets(2));
      expect(find.text('1.'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
      expect(find.text('Nf3'), findsOneWidget);
      StackedMoveItem item(String san) => tester.widget<StackedMoveItem>(
        find.ancestor(of: find.text(san), matching: find.byType(StackedMoveItem)).first,
      );
      expect(item('e4').current, isNot(true));
      expect(item('e5').current, true);
      expect(item('Nf3').current, isNot(true));
      expect(
        tester.widget<Expanded>(
          find.ancestor(of: find.text('e4'), matching: find.byType(Expanded)).first,
        ),
        isNotNull,
      );
    });

    testWidgets('taps dispatch move key plus one and respect pieceNotation', (tester) async {
      final tapped = <int>[];

      await tester.pumpWidget(
        _app(
          MoveList(
            type: MoveListType.stacked,
            slicedMoves: _slicedMoves,
            currentMoveIndex: 0,
            onSelectMove: tapped.add,
          ),
          notation: PieceNotation.letter,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nc6'));
      await tester.pump();

      expect(tapped, [4]);
      expect(tester.widget<Text>(find.text('Nc6')).style?.fontFamily, SrsText.ui);
    });
  });
}
