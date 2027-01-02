import 'dart:async';

import 'package:chess_srs/l10n/l10n.dart';
import 'package:chess_srs/src/model/account/account_repository.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/user/profile.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/account/edit_profile_screen.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_provider_scope.dart';

class _MockAccountRepository extends Mock implements AccountRepository {}

User _userWithProfile() {
  return User(
    id: const UserId('alice'),
    username: 'alice',
    perfs: const IMap.empty(),
    profile: Profile(
      bio: 'Chess addict',
      location: 'Paris',
      realName: 'Alice Dupont',
      fideRating: 2200,
      links: IList([SocialLink.fromUrl('https://github.com/octocat')!]),
    ),
  );
}

void main() {
  group('EditProfileScreen', () {
    testWidgets('shows a progress indicator while the account is loading', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EditProfileScreen(),
        overrides: {
          accountProvider: accountProvider.overrideWith((ref) => Completer<User?>().future),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('shows the error message when loading the account fails', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EditProfileScreen(),
        overrides: {
          accountProvider: accountProvider.overrideWith(
            (ref) => Future<User?>.error(StateError('account boom')),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.textContaining('account boom'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('shows the must-be-logged-in message when signed out', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EditProfileScreen(),
        overrides: {accountProvider: accountProvider.overrideWith((ref) => Future.value(null))},
      );

      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump();

      final context = tester.element(find.byType(EditProfileScreen));
      final l10n = AppLocalizations.of(context);

      expect(find.text(l10n.mobileMustBeLoggedIn), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('renders the profile form prefilled with the account values', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EditProfileScreen(),
        overrides: {
          accountProvider: accountProvider.overrideWith((ref) => Future.value(_userWithProfile())),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump();

      final context = tester.element(find.byType(EditProfileScreen));
      final l10n = AppLocalizations.of(context);

      expect(find.text(l10n.editProfile), findsOneWidget);
      expect(find.text(l10n.allInformationIsPublicAndOptional), findsOneWidget);

      // Every form section label is present.
      expect(find.text(l10n.biography), findsOneWidget);
      expect(find.text(l10n.flair), findsOneWidget);
      expect(find.text(l10n.countryRegion), findsOneWidget);
      expect(find.text(l10n.location), findsOneWidget);
      expect(find.text(l10n.realName), findsOneWidget);
      expect(find.text(l10n.xRating('FIDE')), findsOneWidget);
      expect(find.text(l10n.xRating('USCF')), findsOneWidget);
      expect(find.text(l10n.xRating('ECF')), findsOneWidget);
      expect(find.text(l10n.xRating('RCF')), findsOneWidget);
      expect(find.text(l10n.xRating('CFC')), findsOneWidget);
      expect(find.text(l10n.xRating('DSB')), findsOneWidget);
      expect(find.text(l10n.socialMediaLinks), findsOneWidget);
      expect(find.text(l10n.apply), findsOneWidget);

      // No flair set yet: the picker shows its placeholder.
      expect(find.text(l10n.setFlair), findsOneWidget);

      // The text fields are prefilled with the current account values.
      final fieldTexts = tester
          .widgetList<TextField>(find.byType(TextField))
          .map((field) => field.controller!.text)
          .toSet();
      expect(
        fieldTexts,
        containsAll([
          'Chess addict',
          'Paris',
          'Alice Dupont',
          '2200',
          'https://github.com/octocat',
        ]),
      );
    });

    testWidgets('an out-of-range FIDE rating blocks save; a valid one submits the profile', (
      tester,
    ) async {
      final repo = _MockAccountRepository();
      when(() => repo.saveProfile(any())).thenAnswer((_) async {});
      final app = await makeTestProviderScopeApp(
        tester,
        home: const EditProfileScreen(),
        overrides: {
          accountProvider: accountProvider.overrideWith((ref) => Future.value(_userWithProfile())),
          accountRepositoryProvider: accountRepositoryProvider.overrideWithValue(repo),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump();

      final context = tester.element(find.byType(EditProfileScreen));
      final l10n = AppLocalizations.of(context);

      final fideField = find
          .descendant(
            of: find
                .ancestor(of: find.text(l10n.xRating('FIDE')), matching: find.byType(Column))
                .first,
            matching: find.byType(TextField),
          )
          .first;

      // Out-of-range rating: validation error, and nothing is saved.
      await tester.enterText(fideField, '1000');
      await tester.pump();
      await tester.ensureVisible(find.text(l10n.apply));
      await tester.pump();
      await tester.tap(find.text(l10n.apply));
      await tester.pump();

      expect(find.text('Rating must be between 1400 and 3000'), findsOneWidget);
      verifyNever(() => repo.saveProfile(any()));

      // In-range rating: the error clears and the profile is submitted.
      await tester.enterText(fideField, '2200');
      await tester.pump();
      await tester.ensureVisible(find.text(l10n.apply));
      await tester.pump();
      await tester.tap(find.text(l10n.apply));
      await tester.pump();

      expect(find.text('Rating must be between 1400 and 3000'), findsNothing);

      final saved =
          verify(() => repo.saveProfile(captureAny())).captured.single as Map<String, String>;
      expect(saved['fideRating'], '2200');

      // Success feedback: a snackbar is shown and the screen pops.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.success), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(EditProfileScreen), findsNothing);
    });
  });
}
