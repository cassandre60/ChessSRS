import 'package:chess_srs/src/design/design.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/user/game_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('GameHistoryScreen', () {
    const user = LightUser(id: UserId('testuser'), name: 'TestUser');

    testWidgets('renders header and controls', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameHistoryScreen(user: null, isOnline: false),
      );

      await tester.pumpWidget(app);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(tester.takeException(), isNull);
      expect(find.byType(SrsPageHead), findsOneWidget);
      expect(find.byIcon(Icons.filter_list), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz), findsOneWidget);
      expect(find.text('No games found'), findsOneWidget);
    });

    testWidgets('shows the signed-in user name in the head', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameHistoryScreen(user: user, isOnline: true),
      );

      await tester.pumpWidget(app);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(tester.takeException(), isNull);
      expect(find.text('TestUser'), findsOneWidget);
    });

    testWidgets(
      'opens the display mode sheet from the header menu button',
      variant: kPlatformVariant,
      (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: const GameHistoryScreen(user: null, isOnline: false),
        );

        await tester.pumpWidget(app);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.byIcon(Icons.more_horiz), findsOneWidget);
        await tester.tap(find.byType(SrsIconButton));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.text('DISPLAY MODE'), findsOneWidget);
        expect(find.text('Detailed'), findsOneWidget);
        expect(find.text('Compact'), findsOneWidget);
      },
    );
  });
}
