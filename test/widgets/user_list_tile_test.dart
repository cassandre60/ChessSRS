import 'package:chess_srs/src/constants.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/widgets/user.dart';
import 'package:chess_srs/src/widgets/user_list_tile.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of [UserListTile], so
/// each test below states the behavior it pins rather than citing an unrelated
/// invariant id.
UserPerf _perf({required int rating, int ratingDeviation = 10, int? games, int? runs}) => UserPerf(
  rating: rating,
  ratingDeviation: ratingDeviation,
  progression: 0,
  games: games,
  runs: runs,
);

User _user(String name, IMap<Perf, UserPerf> perfs) =>
    User(id: UserId.fromUserName(name), username: name, perfs: perfs);

void main() {
  group('UserListTile', () {
    testWidgets('fromLightUser renders name and forwards identity without a rating', (
      WidgetTester tester,
    ) async {
      final lightUser = LightUser(
        id: UserId.fromUserName('Alice'),
        name: 'Alice',
        title: 'FM',
        flair: 'flair',
        patronColor: 3,
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(body: UserListTile.fromLightUser(lightUser)),
      );
      await tester.pumpWidget(app);

      expect(find.text('Alice'), findsOneWidget);
      final fullName = tester.widget<UserFullNameWidget>(find.byType(UserFullNameWidget));
      expect(fullName.user?.name, 'Alice');
      expect(fullName.user?.title, 'FM');
      expect(fullName.user?.flair, 'flair');
      expect(fullName.user?.patronColor, 3);
      final listTile = tester.widget<ListTile>(find.byType(ListTile));
      expect(listTile.trailing, isNull);
      expect(listTile.onTap, isNull);
    });

    testWidgets('calls onTap for fromLightUser and fromUser', (WidgetTester tester) async {
      var lightTaps = 0;
      var userTaps = 0;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Column(
            children: [
              UserListTile.fromLightUser(
                LightUser(id: UserId.fromUserName('Alice'), name: 'Alice'),
                onTap: () => lightTaps++,
              ),
              UserListTile.fromUser(_user('Bob', IMap(const {})), onTap: () => userTaps++),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app);

      await tester.tap(find.text('Alice'));
      await tester.tap(find.text('Bob'));
      expect(lightTaps, 1);
      expect(userTaps, 1);
    });

    testWidgets('fromUser shows the qualifying perf with the most games', (
      WidgetTester tester,
    ) async {
      final user = _user(
        'Carol',
        IMap({
          Perf.bullet: _perf(rating: 2100, games: 5),
          Perf.blitz: _perf(rating: 1800, games: 42),
          Perf.rapid: _perf(rating: 1900, games: 12),
        }),
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(body: UserListTile.fromUser(user)),
      );
      await tester.pumpWidget(app);

      expect(find.text('Carol'), findsOneWidget);
      expect(find.text('1800'), findsOneWidget);
      expect(find.text('2100'), findsNothing);
      expect(find.text('1900'), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is Icon && w.icon == Perf.blitz.icon && w.size == 16),
        findsOneWidget,
      );
    });

    testWidgets('fromUser ignores zero-game, runs-only and provisional perfs', (
      WidgetTester tester,
    ) async {
      final user = _user(
        'Dave',
        IMap({
          Perf.bullet: _perf(rating: 2400, games: 100, ratingDeviation: kClueLessDeviation),
          Perf.blitz: _perf(rating: 2500, games: 0),
          Perf.rapid: _perf(rating: 2600, runs: 9),
          Perf.classical: _perf(rating: 1500, games: 8, ratingDeviation: 20),
        }),
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(body: UserListTile.fromUser(user)),
      );
      await tester.pumpWidget(app);

      // The runs-only rapid perf (9) outranks classical (8) once the
      // provisional and zero-game perfs are filtered out.
      expect(find.text('2600'), findsOneWidget);
      expect(find.text('2400'), findsNothing);
      expect(find.text('2500'), findsNothing);
      expect(find.text('1500'), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is Icon && w.icon == Perf.rapid.icon && w.size == 16),
        findsOneWidget,
      );
    });

    testWidgets('fromUser shows no rating when no perf qualifies', (WidgetTester tester) async {
      final user = _user(
        'Eve',
        IMap({
          Perf.blitz: _perf(rating: 1700, games: 3, ratingDeviation: kClueLessDeviation + 1),
          Perf.rapid: _perf(rating: 1600, games: 0),
        }),
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(body: UserListTile.fromUser(user)),
      );
      await tester.pumpWidget(app);

      expect(find.text('Eve'), findsOneWidget);
      expect(find.text('1700'), findsNothing);
      expect(find.text('1600'), findsNothing);
      expect(find.byWidgetPredicate((w) => w is Icon && w.size == 16), findsNothing);
      expect(find.byWidgetPredicate((w) => w is SizedBox && w.child == null), findsOneWidget);
    });
  });
}
