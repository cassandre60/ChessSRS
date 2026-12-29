import 'package:chess_srs/src/model/account/account_repository.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/network/http.dart';
import 'package:chess_srs/src/view/account/profile_screen.dart';
import 'package:chess_srs/src/view/user/user_or_profile_screen.dart';
import 'package:chess_srs/src/view/user/user_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final client = MockClient((request) {
  if (request.url.path == '/api/mobile/profile/$testUserId') {
    return mockResponse(userProfileResponse, 200);
  }
  return mockResponse('', 404);
});

void main() {
  group('UserOrProfileScreen', () {
    testWidgets('shows UserScreen when not signed in', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserOrProfileScreen(user: testUser),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(UserScreen), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
    });

    testWidgets('shows ProfileScreen when viewing own profile', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: UserOrProfileScreen(user: fakeAuthUser.user),
        authUser: fakeAuthUser,
        overrides: {accountProvider: accountProvider.overrideWith((ref) => null)},
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(UserScreen), findsNothing);
    });

    testWidgets('shows UserScreen when signed in as a different user', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserOrProfileScreen(user: testUser),
        authUser: fakeAuthUser,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(UserScreen), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
    });
  });
}

const testUserName = 'FakeUserName';
const testUserId = UserId('fakeusername');
const testUser = LightUser(id: testUserId, name: testUserName);
const userProfileResponse = '''
{
  "id": "fakeusername",
  "username": "FakeUserName",
  "createdAt": 1290415680000,
  "seenAt": 1290415680000,
  "perfs": {},
  "url": "https://lichess.org/@/FakeUserName",
  "count": {
    "all": 0,
    "rated": 0,
    "draw": 0,
    "loss": 0,
    "win": 0,
    "bookmark": 0,
    "playing": 0,
    "import": 0,
    "me": 0
  },
  "followable": true,
  "following": false,
  "blocking": false
}
''';
