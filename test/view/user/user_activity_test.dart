import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/user/user_activity.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('UserActivityWidget', () {
    const user = LightUser(id: UserId('testuser'), name: 'TestUser');

    testWidgets('renders loading skeleton', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserActivityWidget(activity: AsyncLoading(), user: user),
      );

      await tester.pumpWidget(app);
      // Loading state shows the section header and 10 skeleton rows.
      expect(find.byType(UserActivityWidget), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      // Should render without errors; header text is localized.
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('renders error state', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserActivityWidget(
          activity: AsyncError<IList<UserActivity>>('error', StackTrace.empty),
          user: user,
        ),
      );

      await tester.pumpWidget(app);

      expect(find.text('Could not load user activity'), findsOneWidget);
    });

    testWidgets('renders nothing when there is no activity', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserActivityWidget(
          activity: AsyncData(IListConst<UserActivity>([])),
          user: user,
        ),
      );

      await tester.pumpWidget(app);

      expect(find.byType(SizedBox), findsWidgets);
      expect(find.byType(UserActivityEntry), findsNothing);
    });

    testWidgets('renders a game activity entry', variant: kPlatformVariant, (tester) async {
      final activity = UserActivity(
        startTime: DateTime.utc(2026, 1, 2),
        endTime: DateTime.utc(2026, 1, 2, 1),
        games: IMap({
          Perf.blitz: const UserActivityScore(
            win: 3,
            loss: 1,
            draw: 2,
            ratingBefore: 1500,
            ratingAfter: 1512,
          ),
        }),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: UserActivityWidget(activity: AsyncData(IList([activity])), user: user),
      );

      await tester.pumpWidget(app);

      expect(find.byType(UserActivityEntry), findsOneWidget);
      expect(find.byType(BriefGameResultBox), findsOneWidget);
    });
  });
}
