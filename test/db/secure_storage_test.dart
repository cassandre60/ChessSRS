import 'package:chess_srs/src/db/secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SecureStorage', () {
    test('instance is initialized', () {
      final storage = SecureStorage.instance;
      expect(storage, isNotNull);
    });
  });
}
