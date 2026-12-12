import 'dart:convert';

import 'package:chess_srs/src/model/auth/auth_storage.dart';
import 'package:chess_srs/src/model/auth/auth_user.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testUser = LightUser(
    id: UserId('testuser'),
    name: 'TestUser',
    title: 'GM',
    flair: 'nature.seedling',
    isOnline: true,
  );
  const authUser = AuthUser(user: testUser, token: 'tok-123');

  group('AuthStorage', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
    });

    test('read returns null when no session is stored', () async {
      final result = await const AuthStorage().read();

      expect(result, isNull);
    });

    test('write stores JSON and read returns the round-tripped user', () async {
      await const AuthStorage().write(authUser);
      final result = await const AuthStorage().read();

      expect(result, authUser);
      expect(result?.token, 'tok-123');
      expect(result?.user.id, const UserId('testuser'));
      expect(result?.user.name, 'TestUser');
      expect(result?.user.title, 'GM');
      expect(result?.user.flair, 'nature.seedling');
      expect(result?.user.isOnline, true);
    });

    test('read decodes a stored auth payload shape', () async {
      final stored = jsonEncode(<String, dynamic>{
        'user': <String, dynamic>{
          'id': 'alice',
          'name': 'Alice',
          'title': null,
          'flair': null,
          'patronColor': null,
          'isOnline': false,
        },
        'token': 'lip_abc',
      });
      FlutterSecureStorage.setMockInitialValues(<String, String>{kAuthStorageKey: stored});

      final result = await const AuthStorage().read();

      expect(result, isNotNull);
      expect(result!.token, 'lip_abc');
      expect(result.user.id, const UserId('alice'));
      expect(result.user.name, 'Alice');
      expect(result.user.isPatron, isFalse);
    });

    test('delete removes the stored session', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        kAuthStorageKey: jsonEncode(authUser.toJson()),
      });

      await const AuthStorage().delete();
      final result = await const AuthStorage().read();

      expect(result, isNull);
    });
  });
}
