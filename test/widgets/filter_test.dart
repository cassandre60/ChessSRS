import 'package:chess_srs/src/widgets/filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

enum _Fruit { apple, banana, cherry }

void main() {
  group('Filter', () {
    testWidgets('renders optional title and choice labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Filter<_Fruit>(
              filterName: 'Fruits',
              filterType: FilterType.singleChoice,
              choices: _Fruit.values,
              choiceSelected: (_) => false,
              choiceLabel: (choice) => Text(choice.name),
              onSelected: (_, _) {},
            ),
          ),
        ),
      );

      expect(find.text('Fruits'), findsOneWidget);
      expect(find.text('apple'), findsOneWidget);
      expect(find.text('banana'), findsOneWidget);
      expect(find.text('cherry'), findsOneWidget);
    });

    testWidgets('singleChoice uses ChoiceChip and reports selection', (tester) async {
      _Fruit? selectedValue;
      bool? selectedState;
      final selected = <_Fruit>{_Fruit.banana};

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Filter<_Fruit>(
                  filterType: FilterType.singleChoice,
                  choices: _Fruit.values,
                  choiceSelected: selected.contains,
                  choiceLabel: (choice) => Text(choice.name),
                  onSelected: (value, isSelected) {
                    selectedValue = value;
                    selectedState = isSelected;
                    setState(() {
                      if (isSelected) {
                        selected
                          ..clear()
                          ..add(value);
                      } else {
                        selected.remove(value);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byType(ChoiceChip), findsNWidgets(3));
      expect(find.byType(FilterChip), findsNothing);

      final bananaChip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'banana'));
      final appleChip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'apple'));
      expect(bananaChip.selected, isTrue);
      expect(appleChip.selected, isFalse);

      await tester.tap(find.text('apple'));
      await tester.pump();

      expect(selectedValue, _Fruit.apple);
      expect(selectedState, isTrue);
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'apple')).selected, isTrue);
    });

    testWidgets('multipleChoice uses FilterChip and can toggle independently', (tester) async {
      final selected = <_Fruit>{_Fruit.apple, _Fruit.cherry};

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Filter<_Fruit>(
                  filterType: FilterType.multipleChoice,
                  choices: _Fruit.values,
                  showCheckmark: false,
                  choiceSelected: selected.contains,
                  choiceLabel: (choice) => Text(choice.name),
                  onSelected: (value, isSelected) {
                    setState(() {
                      if (isSelected) {
                        selected.add(value);
                      } else {
                        selected.remove(value);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byType(FilterChip), findsNWidgets(3));
      expect(find.byType(ChoiceChip), findsNothing);

      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'apple')).selected, isTrue);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'banana')).selected,
        isFalse,
      );
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'cherry')).selected, isTrue);
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'apple')).showCheckmark,
        isFalse,
      );

      await tester.tap(find.text('banana'));
      await tester.pump();
      expect(selected, contains(_Fruit.banana));

      await tester.tap(find.text('apple'));
      await tester.pump();
      expect(selected, isNot(contains(_Fruit.apple)));
      expect(selected, containsAll(<_Fruit>{_Fruit.banana, _Fruit.cherry}));
    });
  });
}
