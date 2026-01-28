import 'package:flutter_test/flutter_test.dart';
import 'package:simplechat/models/user.dart';

void main() {
  group('User Model Tests', () {
    const testUsername = 'john_doe';
    const testId = 'user_123';

    group('Constructor', () {
      test('creates a User instance with username and id', () {
        final user = User(username: testUsername, id: testId);

        expect(user.username, testUsername);
        expect(user.id, testId);
      });
    });

    group('fromJson factory', () {
      test('creates a User from JSON data', () {
        final jsonData = {
          'username': testUsername,
          'id': testId,
        };

        final user = User.fromJson(jsonData);

        expect(user.username, testUsername);
        expect(user.id, testId);
      });

      test('creates a User with different usernames and ids', () {
        final jsonData = {
          'username': 'alice_smith',
          'id': 'user_456',
        };

        final user = User.fromJson(jsonData);

        expect(user.username, 'alice_smith');
        expect(user.id, 'user_456');
      });
    });

    group('Equality and comparison', () {
      test('two User instances with same data are equal', () {
        final user1 = User(username: testUsername, id: testId);
        final user2 = User(username: testUsername, id: testId);

        expect(user1.username == user2.username, true);
        expect(user1.id == user2.id, true);
      });

      test('two User instances with different data are not equal', () {
        final user1 = User(username: testUsername, id: testId);
        final user2 = User(username: 'different_user', id: 'user_999');

        expect(user1.username == user2.username, false);
        expect(user1.id == user2.id, false);
      });
    });

    group('Data validation', () {
      test('User can have empty username', () {
        final user = User(username: '', id: testId);

        expect(user.username, '');
        expect(user.id, testId);
      });

      test('User can have special characters in username', () {
        final specialUsername = 'user@#_123';
        final user = User(username: specialUsername, id: testId);

        expect(user.username, specialUsername);
      });

      test('User can have long username', () {
        final longUsername = 'a' * 100;
        final user = User(username: longUsername, id: testId);

        expect(user.username, longUsername);
        expect(user.username.length, 100);
      });
    });
  });
}
