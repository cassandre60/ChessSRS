// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/design/srs_search_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../binding.dart';
import '../test_provider_scope.dart';

void main() {
  setUpAll(TestLichessBinding.ensureInitialized);

  group('SrsSearchField', () {
    testWidgets('renders placeholder, search icon, and no clear button by default', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: Scaffold(
            body: SrsSearchField(
              controller: controller,
              onChanged: (_) {},
              placeholder: 'Find opening',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Find opening'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('shows clear button when onClear is provided and invokes it', (tester) async {
      final controller = TextEditingController(text: 'sicilian');
      addTearDown(controller.dispose);
      var cleared = 0;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: Scaffold(
            body: SrsSearchField(
              controller: controller,
              onChanged: (_) {},
              onClear: () => cleared++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      expect(cleared, 1);
    });

    testWidgets('forwards typed text to onChanged', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final values = <String>[];

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: Scaffold(
            body: SrsSearchField(controller: controller, onChanged: values.add),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'caro');
      await tester.pump();

      expect(values, ['caro']);
      expect(controller.text, 'caro');
    });
  });
}
