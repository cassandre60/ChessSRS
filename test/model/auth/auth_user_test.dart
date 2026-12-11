import 'dart:convert';

import 'package:chess_srs/src/model/auth/auth_user.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthUser', () {
    const user = LightUser(
      id: UserId('testuser'),
      name: 'TestUser',
      title: 'GM',
      flair: 'nature.seedling',
      patronColor: 2,
      isOnline: true,
    );

    test('toJson contains token and user fields', () {
      const authUser = AuthUser(user: user, token: 'tok-123');

      final json = authUser.toJson();

      expect(json['token'], 'tok-123');
      expect(json['user'], isA<LightUser>());
      final serializedUser = json['user'] as LightUser;
      expect(serializedUser.id, const UserId('testuser'));
      expect(serializedUser.name, 'TestUser');
    });

    test('JSON string round-trip preserves token and user (storage contract)', () {
      const original = AuthUser(user: user, token: 'secret-token');

      // Mirrors AuthStorage: jsonEncode(toJson()) then fromJson(jsonDecode()).
      final encoded = jsonEncode(original.toJson());
      final roundTripped = AuthUser.fromJson(jsonDecode(encoded) as Map<String, dynamic>);

      expect(roundTripped, original);
      expect(roundTripped.token, 'secret-token');
      expect(roundTripped.user.id, const UserId('testuser'));
      expect(roundTripped.user.name, 'TestUser');
      expect(roundTripped.user.title, 'GM');
      expect(roundTripped.user.flair, 'nature.seedling');
      expect(roundTripped.user.patronColor, 2);
      expect(roundTripped.user.isOnline, true);
    });

    test('fromJson reads a stored auth payload shape', () {
      final json = <String, dynamic>{
        'user': <String, dynamic>{
          'id': 'alice',
          'name': 'Alice',
          'title': null,
          'flair': null,
          'patronColor': null,
          'isOnline': false,
        },
        'token': 'lip_abc',
      };

      final authUser = AuthUser.fromJson(json);

      expect(authUser.token, 'lip_abc');
      expect(authUser.user.id, const UserId('alice'));
      expect(authUser.user.name, 'Alice');
      expect(authUser.user.isPatron, isFalse);
      expect(authUser.user.isBot, isFalse);
      expect(authUser.user.isOnline, isFalse);
    });
  });
}
