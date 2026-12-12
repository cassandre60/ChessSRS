import 'package:chess_srs/src/widgets/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SettingsListTile', () {
    testWidgets('renders label and value and handles tap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsListTile(
              settingsLabel: const Text('Theme'),
              settingsValue: 'Dark',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);

      await tester.tap(find.byType(SettingsListTile));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('shows trailing widget instead of value when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsListTile(
              settingsLabel: const Text('Engine'),
              settingsValue: 'Stockfish',
              trailing: const Text('Loading...'),
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Loading...'), findsOneWidget);
      expect(find.text('Stockfish'), findsNothing);
    });

    testWidgets('shows explanation subtitle when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsListTile(
              settingsLabel: const Text('Sound'),
              settingsValue: 'On',
              explanation: 'Play move sounds during games.',
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Play move sounds during games.'), findsOneWidget);
    });
  });

  group('SwitchSettingTile', () {
    testWidgets('renders value and reports changes', (tester) async {
      bool? changed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwitchSettingTile(
              title: const Text('Notifications'),
              value: false,
              onChanged: (value) => changed = value,
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      expect(tester.widget<Switch>(switchFinder).value, isFalse);

      await tester.tap(switchFinder);
      await tester.pump();

      expect(changed, isTrue);
    });
  });

  group('ChoicePicker', () {
    testWidgets('marks selected item and calls callback on selection', (tester) async {
      String? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChoicePicker<String>(
              choices: const ['a', 'b', 'c'],
              selectedItem: 'b',
              titleBuilder: (choice) => Text(choice),
              onSelectedItemChanged: (choice) => selected = choice,
            ),
          ),
        ),
      );

      // Selected item has a check icon.
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('c'));
      await tester.pump();

      expect(selected, 'c');
    });

    testWidgets('disables tiles when no callback is provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChoicePicker<String>(
              choices: const ['a', 'b'],
              selectedItem: 'a',
              titleBuilder: (choice) => Text(choice),
              onSelectedItemChanged: null,
            ),
          ),
        ),
      );

      final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
      expect(tiles, hasLength(2));
      expect(tiles.every((tile) => tile.enabled == false), isTrue);
    });
  });

  group('SettingsSectionTitle', () {
    testWidgets('renders section title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SettingsSectionTitle('General'))),
      );

      expect(find.text('General'), findsOneWidget);
    });
  });
}
