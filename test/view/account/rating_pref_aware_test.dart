import 'dart:async';

import 'package:chess_srs/src/model/account/account_preferences.dart';
import 'package:chess_srs/src/view/account/rating_pref_aware.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_provider_scope.dart';

void main() {
  group('RatingPrefAware', () {
    testWidgets('shows child when ratings are enabled', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RatingPrefAware(
          child: Text('rating'),
          orElse: Text('hidden'),
        ),
        overrides: {
          showRatingsPrefProvider: showRatingsPrefProvider.overrideWith(
            (ref) async => ShowRatings.yes,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('rating'), findsOneWidget);
      expect(find.text('hidden'), findsNothing);
    });

    testWidgets(
      'shows child when ratings are hidden only in-game and not in an active game',
      (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: const RatingPrefAware(
            child: Text('rating'),
            orElse: Text('hidden'),
          ),
          overrides: {
            showRatingsPrefProvider: showRatingsPrefProvider.overrideWith(
              (ref) async => ShowRatings.exceptInGame,
            ),
          },
        );
        await tester.pumpWidget(app);
        await tester.pump();

        expect(find.text('rating'), findsOneWidget);
        expect(find.text('hidden'), findsNothing);
      },
    );

    testWidgets('shows orElse when ratings are hidden in an active game', (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RatingPrefAware(
          isActiveGameOfCurrentUser: true,
          child: Text('rating'),
          orElse: Text('hidden'),
        ),
        overrides: {
          showRatingsPrefProvider: showRatingsPrefProvider.overrideWith(
            (ref) async => ShowRatings.exceptInGame,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('rating'), findsNothing);
      expect(find.text('hidden'), findsOneWidget);
    });

    testWidgets('shows orElse when ratings are disabled', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RatingPrefAware(
          child: Text('rating'),
          orElse: Text('hidden'),
        ),
        overrides: {
          showRatingsPrefProvider: showRatingsPrefProvider.overrideWith(
            (ref) async => ShowRatings.no,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('rating'), findsNothing);
      expect(find.text('hidden'), findsOneWidget);
    });

    testWidgets('shows orElse while the preference is loading', (tester) async {
      final completer = Completer<ShowRatings>();
      final app = await makeTestProviderScopeApp(
        tester,
        home: const RatingPrefAware(
          child: Text('rating'),
          orElse: Text('hidden'),
        ),
        overrides: {
          showRatingsPrefProvider: showRatingsPrefProvider.overrideWith(
            (ref) => completer.future,
          ),
        },
      );
      await tester.pumpWidget(app);

      expect(find.text('rating'), findsNothing);
      expect(find.text('hidden'), findsOneWidget);
    });
  });
}
