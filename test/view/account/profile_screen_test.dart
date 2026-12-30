import 'dart:async';

import 'package:chess_srs/src/model/account/account_repository.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/account/profile_screen.dart';
import 'package:chess_srs/src/widgets/feedback.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  group('ProfileScreen', () {
    testWidgets('shows loading indicator while account loads', (WidgetTester tester) async {
      final completer = Completer<User?>();

      final app = await makeTestProviderScopeApp(
        tester,
        home: const ProfileScreen(),
        overrides: {accountProvider: accountProvider.overrideWith((ref) => completer.future)},
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows retry on account load error', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const ProfileScreen(),
        overrides: {
          accountProvider: accountProvider.overrideWith((ref) => Future<User?>.error('boom')),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenRetryRequest), findsOneWidget);
    });

    testWidgets('shows sign-in prompt when there is no user', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const ProfileScreen(),
        overrides: {accountProvider: accountProvider.overrideWith((ref) => null)},
      );

      await tester.pumpWidget(app);
      // Use pump() not pumpAndSettle() - there is no ongoing animation.
      await tester.pump();
      await tester.pump();

      expect(find.text('You must be logged in to view this page.'), findsOneWidget);
    });
  });
}
