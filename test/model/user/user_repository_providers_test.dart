import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/common/perf.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/model/user/user_repository.dart';
import 'package:chess_srs/src/model/user/user_repository_providers.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

const _testUser = User(
  id: UserId('magnus'),
  username: 'magnus',
  perfs: IMapConst<Perf, UserPerf>({}),
);

const _testStats = UserPerfStats(
  rating: 2800,
  deviation: 45,
  totalGames: 100,
  progress: 10,
  berserkGames: 0,
  tournamentGames: 0,
  ratedGames: 100,
  wonGames: 60,
  lostGames: 20,
  drawnGames: 20,
  disconnections: 0,
  timePlayed: Duration.zero,
);

void main() {
  group('user_repository_providers', () {
    test('userProvider fetches user with canChallenge enabled', () async {
      final repo = MockUserRepository();
      const id = UserId('magnus');

      when(() => repo.getUser(id, withCanChallenge: true)).thenAnswer((_) async => _testUser);

      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final result = await container.read(userProvider(id).future);

      expect(result, same(_testUser));
      verify(() => repo.getUser(id, withCanChallenge: true)).called(1);
    });

    test('userPerfStatsProvider fetches stats for user and perf', () async {
      final repo = MockUserRepository();
      const id = UserId('magnus');

      when(() => repo.getPerfStats(id, Perf.blitz)).thenAnswer((_) async => _testStats);

      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final result = await container.read(userPerfStatsProvider((id, Perf.blitz)).future);

      expect(result, same(_testStats));
      verify(() => repo.getPerfStats(id, Perf.blitz)).called(1);
    });

    test('autoCompleteUserProvider debounces and returns autocomplete results', () {
      fakeAsync((async) {
        final repo = MockUserRepository();
        const term = 'mag';
        final users = IList<LightUser>(const [LightUser(id: UserId('magnus'), name: 'Magnus')]);

        when(() => repo.autocompleteUser(term)).thenAnswer((_) async => users);

        final container = ProviderContainer(
          overrides: [userRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        // Keep provider alive; first read triggers the debounce delay.
        final subscription = container.listen(autoCompleteUserProvider(term), (_, _) {});
        addTearDown(subscription.close);

        // Before debounce elapses, repository must not be called.
        async.elapse(const Duration(milliseconds: 100));
        verifyNever(() => repo.autocompleteUser(term));

        // After debounce elapses, the request completes.
        async.elapse(const Duration(milliseconds: 250));
        async.flushMicrotasks();

        expect(subscription.read().requireValue, equals(users));
        verify(() => repo.autocompleteUser(term)).called(1);
      });
    });

    test('autoCompleteUserProvider cancels when disposed during debounce', () {
      fakeAsync((async) {
        final repo = MockUserRepository();
        const term = 'mag';

        when(() => repo.autocompleteUser(term)).thenAnswer((_) async => IList<LightUser>(const []));

        final container = ProviderContainer(
          overrides: [userRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        final sub = container.listen(autoCompleteUserProvider(term), (_, _) {});
        // Dispose before the 300ms debounce elapses.
        async.elapse(const Duration(milliseconds: 50));
        sub.close();
        async.elapse(const Duration(milliseconds: 350));
        async.flushMicrotasks();

        verifyNever(() => repo.autocompleteUser(term));
      });
    });
  });
}
