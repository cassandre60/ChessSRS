import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/user/perf_cards.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

User _makeUser(IMap<Perf, UserPerf> perfs) {
  return User(id: const UserId('testuser'), username: 'testuser', perfs: perfs);
}

UserPerf _perf({
  required int rating,
  required int ratingDeviation,
  required int nb,
  int progression = 0,
}) {
  return UserPerf(
    rating: rating,
    ratingDeviation: ratingDeviation,
    progression: progression,
    games: nb,
  );
}

void main() {
  group('PerfCards', () {
    testWidgets('renders nothing when there are no eligible perfs', variant: kPlatformVariant, (
      tester,
    ) async {
      final user = _makeUser(const IMap<Perf, UserPerf>.empty());

      final app = await makeTestProviderScopeApp(tester, home: PerfCards(user: user, isMe: false));

      await tester.pumpWidget(app);

      expect(find.byType(Card), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('shows eligible game perfs and hides ineligible ones', variant: kPlatformVariant, (
      tester,
    ) async {
      final user = _makeUser(
        IMap<Perf, UserPerf>({
          Perf.blitz: _perf(rating: 1800, ratingDeviation: 45, nb: 120, progression: 15),
          Perf.rapid: _perf(rating: 1700, ratingDeviation: 60, nb: 20),
          // hidden: too few/no games
          Perf.bullet: _perf(rating: 1500, ratingDeviation: 50, nb: 0),
          // hidden: rating deviation too high (>= kClueLessDeviation)
          Perf.classical: _perf(rating: 1600, ratingDeviation: 300, nb: 50),
        }),
      );

      final app = await makeTestProviderScopeApp(tester, home: PerfCards(user: user, isMe: false));

      await tester.pumpWidget(app);

      // Only blitz and rapid are eligible.
      expect(find.byType(Card), findsNWidgets(2));
      expect(find.text('1800'), findsOneWidget);
      expect(find.text('1700'), findsOneWidget);
      expect(find.text('1500'), findsNothing);
      expect(find.text('1600'), findsNothing);
    });

    testWidgets('sorts perfs by number of games descending', variant: kPlatformVariant, (
      tester,
    ) async {
      final user = _makeUser(
        IMap<Perf, UserPerf>({
          Perf.rapid: _perf(rating: 1700, ratingDeviation: 60, nb: 20),
          Perf.blitz: _perf(rating: 1800, ratingDeviation: 45, nb: 120),
          Perf.bullet: _perf(rating: 1500, ratingDeviation: 50, nb: 5),
        }),
      );

      final app = await makeTestProviderScopeApp(tester, home: PerfCards(user: user, isMe: false));

      await tester.pumpWidget(app);

      // First card should be blitz (120 games), then rapid (20), then bullet (5).
      final cards = tester.widgetList<Card>(find.byType(Card)).toList();
      expect(cards.length, 3);

      // Verify ordering by checking rating text positions: 1800 before 1700 before 1500.
      final pos1800 = tester.getTopLeft(find.text('1800'));
      final pos1700 = tester.getTopLeft(find.text('1700'));
      final pos1500 = tester.getTopLeft(find.text('1500'));
      expect(pos1800.dx, lessThan(pos1700.dx));
      expect(pos1700.dx, lessThan(pos1500.dx));
    });
  });
}
