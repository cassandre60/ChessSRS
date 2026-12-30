import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/user/profile.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/user/user_profile.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../test_provider_scope.dart';

void main() {
  group('UserProfileWidget', () {
    testWidgets('renders profile details when present', (tester) async {
      final user = User(
        id: const UserId('testuser'),
        username: 'testuser',
        createdAt: DateTime.utc(2020, 6, 1),
        perfs: const IMap<Perf, UserPerf>.empty(),
        profile: Profile(
          realName: 'Ada Lovelace',
          bio: 'Chess and math.',
          fideRating: 2000,
          location: 'London',
          links: IList([
            SocialLink(site: LinkSite.github, url: Uri.parse('https://github.com/ada')),
          ]),
        ),
        count: const UserGameCount(all: 42, bookmark: 0),
        playTime: const PlayTime(total: Duration(hours: 3, minutes: 20), tv: Duration.zero),
      );

      final app = await makeTestProviderScopeApp(tester, home: UserProfileWidget(user: user));

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('Chess and math.'), findsOneWidget);
      expect(find.textContaining('FIDE'), findsOneWidget);
      expect(find.textContaining('2000'), findsOneWidget);
      expect(find.text('London'), findsOneWidget);
      expect(find.textContaining('Member since'), findsOneWidget);
      expect(find.textContaining('42'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
    });

    testWidgets('shows tos violation warning for another user', (tester) async {
      const user = User(
        id: UserId('other'),
        username: 'other',
        tosViolation: true,
        perfs: IMap<Perf, UserPerf>.empty(),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserProfileWidget(user: user),
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(
        find.text('The Lichess Terms of Service were violated on this account'),
        findsOneWidget,
      );
    });
  });
}
