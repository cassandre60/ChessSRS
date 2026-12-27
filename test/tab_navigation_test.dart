import 'package:chess_srs/src/tab_navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Route<void> _route(String name, {Object? arguments}) {
  return PageRouteBuilder<void>(
    settings: RouteSettings(name: name, arguments: arguments),
    pageBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}

void main() {
  group('RouteStackObserver', () {
    late RouteStackObserver observer;

    setUp(() {
      observer = RouteStackObserver();
    });

    test('containsRoute reflects pushed routes', () {
      final a = _route('/a');
      final b = _route('/b');

      expect(observer.containsRoute('/a'), isFalse);

      observer.didPush(a, null);
      expect(observer.containsRoute('/a'), isTrue);
      expect(observer.containsRoute('/b'), isFalse);

      observer.didPush(b, a);
      expect(observer.containsRoute('/a'), isTrue);
      expect(observer.containsRoute('/b'), isTrue);
    });

    test('containsRoute matches arguments when provided', () {
      observer.didPush(_route('/user', arguments: 'alice'), null);

      expect(observer.containsRoute('/user'), isTrue);
      expect(observer.containsRoute('/user', arguments: 'alice'), isTrue);
      expect(observer.containsRoute('/user', arguments: 'bob'), isFalse);
    });

    test('didPop removes route from stack', () {
      final a = _route('/a');
      final b = _route('/b');
      observer.didPush(a, null);
      observer.didPush(b, a);

      observer.didPop(b, a);
      expect(observer.containsRoute('/b'), isFalse);
      expect(observer.containsRoute('/a'), isTrue);
    });

    test('didRemove removes route from stack', () {
      final a = _route('/a');
      final b = _route('/b');
      observer.didPush(a, null);
      observer.didPush(b, a);

      observer.didRemove(a, null);
      expect(observer.containsRoute('/a'), isFalse);
      expect(observer.containsRoute('/b'), isTrue);
    });

    test('didReplace swaps old route for new route', () {
      final oldRoute = _route('/old');
      final newRoute = _route('/new');
      observer.didPush(oldRoute, null);

      observer.didReplace(newRoute: newRoute, oldRoute: oldRoute);

      expect(observer.containsRoute('/old'), isFalse);
      expect(observer.containsRoute('/new'), isTrue);
    });

    test('didReplace with missing oldRoute still adds newRoute', () {
      final newRoute = _route('/new');
      observer.didReplace(newRoute: newRoute, oldRoute: null);
      expect(observer.containsRoute('/new'), isTrue);
    });

    test('clear empties the tracked stack', () {
      observer.didPush(_route('/a'), null);
      observer.didPush(_route('/b'), null);
      expect(observer.containsRoute('/a'), isTrue);

      observer.clear();

      expect(observer.containsRoute('/a'), isFalse);
      expect(observer.containsRoute('/b'), isFalse);
    });
  });
}
