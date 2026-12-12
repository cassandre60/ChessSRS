import 'package:chess_srs/src/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatCard', () {
    testWidgets('renders stat label and string value', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StatCard('Rating', value: '1500')),
        ),
      );

      expect(find.text('Rating'), findsOneWidget);
      expect(find.text('1500'), findsOneWidget);
      expect(find.text('?'), findsNothing);
    });

    testWidgets('renders placeholder when value and child are absent', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StatCard('Unknown'))));

      expect(find.text('Unknown'), findsOneWidget);
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('renders child when value is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: StatCard('Trend', child: Icon(Icons.trending_up))),
        ),
      );

      expect(find.text('Trend'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
      expect(find.text('?'), findsNothing);
    });

    testWidgets('prefers value over child when both are provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCard('Score', value: '42', child: Icon(Icons.trending_up)),
          ),
        ),
      );

      expect(find.text('42'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsNothing);
    });
  });

  group('StatCardRow', () {
    testWidgets('lays out cards in a row', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCardRow([
              StatCard('A', value: '1'),
              StatCard('B', value: '2'),
              StatCard('C', value: '3'),
            ]),
          ),
        ),
      );

      expect(find.byType(StatCard), findsNWidgets(3));
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });
  });
}
