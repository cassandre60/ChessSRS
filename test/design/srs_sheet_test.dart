import 'package:chess_srs/src/design/srs_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  group('SrsSheetSurface', () {
    testWidgets('renders child and exposes the surface key', (tester) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(tester, home: const SrsSheetSurface(child: Text('hello'))),
      );
      await tester.pumpAndSettle();

      expect(find.text('hello'), findsOneWidget);
      expect(find.byKey(SrsSheetSurface.surfaceKey), findsOneWidget);
    });

    testWidgets('applies explicit width and maxHeight constraints', (tester) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const Center(
            child: SrsSheetSurface(
              width: 240,
              maxHeight: 180,
              child: SizedBox(height: 400, width: 400),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final box = tester.getRect(find.byKey(SrsSheetSurface.surfaceKey));
      expect(box.width, 240);
      expect(box.height, 180);
    });
  });

  group('SrsSheetGrabber', () {
    testWidgets('renders a 36x4 handle', (tester) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const SrsSheetSurface(child: SrsSheetGrabber()),
        ),
      );
      await tester.pumpAndSettle();

      final grabberFinder = find.descendant(
        of: find.byType(SrsSheetGrabber),
        matching: find.byType(Container),
      );
      expect(grabberFinder, findsOneWidget);
      final rect = tester.getRect(grabberFinder);
      expect(rect.width, 36);
      expect(rect.height, 4);
    });
  });

  group('SrsTextInput', () {
    testWidgets('shows hint and forwards onChanged', (tester) async {
      final controller = TextEditingController();
      String? changed;
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: SrsTextInput(
            controller: controller,
            hintText: 'Email',
            onChanged: (v) => changed = v,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'a@b.c');
      expect(changed, 'a@b.c');
      expect(controller.text, 'a@b.c');
    });

    testWidgets('renders error text when provided', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: SrsTextInput(controller: controller, hintText: 'Name', errorText: 'Required'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('SrsFormField', () {
    testWidgets('validates through a Form', (tester) async {
      final controller = TextEditingController();
      final formKey = GlobalKey<FormState>();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: Form(
            key: formKey,
            child: SrsFormField(
              controller: controller,
              hintText: 'Email',
              validator: (v) => (v == null || v.isEmpty) ? 'Missing' : null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Missing'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'x@y.z');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Missing'), findsNothing);
    });
  });
}
