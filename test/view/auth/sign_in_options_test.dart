// Copyright (C) 2024 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/auth/auth_controller.dart';
import 'package:chess_srs/src/view/auth/email_login_screen.dart';
import 'package:chess_srs/src/view/auth/sign_in_options.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

Future<void> openSheet(WidgetTester tester, {_RecordingAuthController? authController}) async {
  final overrides = <ProviderOrFamily, Override>{
    if (authController != null)
      authControllerProvider: authControllerProvider.overrideWith(() => authController),
  };

  final app = await makeTestProviderScopeApp(
    tester,
    home: Consumer(
      builder: (context, ref, _) => Center(
        child: ElevatedButton(
          onPressed: () => showSignInOptions(context, ref),
          child: const Text('Open'),
        ),
      ),
    ),
    overrides: overrides,
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  group('showSignInOptions', () {
    testWidgets('shows browser and email sign-in options', (tester) async {
      await openSheet(tester);

      expect(find.byType(SrsSheetSurface), findsOneWidget);
      expect(find.text('Sign in with the browser'), findsOneWidget);
      expect(find.text('Sign in with an email'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_browser), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline), findsOneWidget);
    });

    testWidgets('browser option triggers sign-in and dismisses the sheet', (tester) async {
      final auth = _RecordingAuthController();
      await openSheet(tester, authController: auth);

      await tester.tap(find.text('Sign in with the browser'));
      await tester.pumpAndSettle();

      expect(auth.signInCalls, 1);
      expect(find.byType(SrsSheetSurface), findsNothing);
    });

    testWidgets('email option navigates to the email login screen', (tester) async {
      await openSheet(tester);

      await tester.tap(find.text('Sign in with an email'));
      await tester.pumpAndSettle();

      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.byType(SrsSheetSurface), findsNothing);
    });
  });
}

class _RecordingAuthController extends AuthController {
  int signInCalls = 0;

  @override
  AuthUser? build() => null;

  @override
  Future<void> signIn() async {
    signInCalls++;
  }
}
