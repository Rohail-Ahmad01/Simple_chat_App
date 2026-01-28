import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:simplechat/providers/chat_provider.dart';
import 'package:simplechat/models/message.dart';
import 'package:simplechat/models/user.dart';
import 'package:simplechat/services/socket_service.dart';

// Mock class for SocketService
class MockSocketService extends Mock implements SocketService {}

void main() {
  group('ChatProvider Tests', () {
    late ChatProvider chatProvider;
    late MockSocketService mockSocketService;

    setUp(() {
      chatProvider = ChatProvider();
    });

    group('Initial State', () {
      test('initializes with empty messages list', () {
        expect(chatProvider.messages, isEmpty);
      });

      test('initializes with empty users list', () {
        expect(chatProvider.users, isEmpty);
      });

      test('initializes with null currentUser', () {
        expect(chatProvider.currentUser, isNull);
      });

      test('initializes with null currentRoom', () {
        expect(chatProvider.currentRoom, isNull);
      });

      test('initializes with isConnected as false', () {
        expect(chatProvider.isConnected, false);
      });
    });

    group('sendMessage method', () {
      test('does not send empty message', () {
        chatProvider.sendMessage('');
        // Verify that no message was sent (socket service not called)
        expect(chatProvider.messages, isEmpty);
      });

      test('does not send whitespace-only message', () {
        chatProvider.sendMessage('   ');
        expect(chatProvider.messages, isEmpty);
      });

      test('sends non-empty message', () {
        final testMessage = 'Hello, Chat!';
        chatProvider.sendMessage(testMessage);
        // Message should be sent to socket service
      });
    });

    group('Messages list management', () {
      test('can add messages to list', () {
        final message = Message(
          id: 'msg_1',
          text: 'Test message',
          sender: 'John',
          senderId: 'user_1',
          timestamp: DateTime.now(),
          room: 'general',
        );

        // Add message directly to list
        chatProvider.messages.add(message);

        expect(chatProvider.messages.length, 1);
        expect(chatProvider.messages.first.text, 'Test message');
      });

      test('messages list maintains order', () {
        final now = DateTime.now();
        final message1 = Message(
          id: 'msg_1',
          text: 'First',
          sender: 'John',
          senderId: 'user_1',
          timestamp: now,
          room: 'general',
        );
        final message2 = Message(
          id: 'msg_2',
          text: 'Second',
          sender: 'Jane',
          senderId: 'user_2',
          timestamp: now.add(Duration(seconds: 1)),
          room: 'general',
        );

        chatProvider.messages.addAll([message1, message2]);

        expect(chatProvider.messages[0].text, 'First');
        expect(chatProvider.messages[1].text, 'Second');
      });
    });

    group('Users list management', () {
      test('can add users to list', () {
        final user = User(username: 'john_doe', id: 'user_1');

        chatProvider.users.add(user);

        expect(chatProvider.users.length, 1);
        expect(chatProvider.users.first.username, 'john_doe');
      });

      test('users list can contain multiple users', () {
        final user1 = User(username: 'john_doe', id: 'user_1');
        final user2 = User(username: 'jane_smith', id: 'user_2');

        chatProvider.users.addAll([user1, user2]);

        expect(chatProvider.users.length, 2);
        expect(chatProvider.users[0].username, 'john_doe');
        expect(chatProvider.users[1].username, 'jane_smith');
      });

      test('can clear users list', () {
        final user1 = User(username: 'john_doe', id: 'user_1');
        final user2 = User(username: 'jane_smith', id: 'user_2');

        chatProvider.users.addAll([user1, user2]);
        chatProvider.users.clear();

        expect(chatProvider.users, isEmpty);
      });
    });

    group('Current user and room', () {
      test('can set current user', () {
        const testUser = 'john_doe';
        chatProvider.connectToServer(
          'http://localhost:3000',
          testUser,
          'general',
        );

        expect(chatProvider.currentUser, testUser);
      });

      test('can set current room', () {
        const testRoom = 'general';
        chatProvider.connectToServer(
          'http://localhost:3000',
          'john_doe',
          testRoom,
        );

        expect(chatProvider.currentRoom, testRoom);
      });

      test('current user and room are set together', () {
        const testUser = 'alice';
        const testRoom = 'tech-talk';
        chatProvider.connectToServer(
          'http://localhost:3000',
          testUser,
          testRoom,
        );

        expect(chatProvider.currentUser, testUser);
        expect(chatProvider.currentRoom, testRoom);
      });
    });

    group('Message creation and parsing', () {
      test('Message can be created from JSON with all fields', () {
        final now = DateTime.now();
        final jsonData = {
          'id': 'msg_1',
          'text': 'Hello',
          'sender': 'John',
          'senderId': 'user_1',
          'timestamp': now.millisecondsSinceEpoch,
          'room': 'general',
        };

        final message = Message.fromJson(jsonData);

        expect(message.id, 'msg_1');
        expect(message.text, 'Hello');
        expect(message.sender, 'John');
        expect(message.senderId, 'user_1');
        expect(message.room, 'general');
      });

      test('Message.formattedTime returns correct format', () {
        final message = Message(
          id: 'msg_1',
          text: 'Test',
          sender: 'John',
          senderId: 'user_1',
          timestamp: DateTime(2025, 1, 20, 14, 30, 0),
          room: 'general',
        );

        expect(message.formattedTime, '14:30');
      });

      test('Message.formattedDate returns correct format', () {
        final message = Message(
          id: 'msg_1',
          text: 'Test',
          sender: 'John',
          senderId: 'user_1',
          timestamp: DateTime(2025, 1, 20, 14, 30, 0),
          room: 'general',
        );

        expect(message.formattedDate, '20/01/2025');
      });
    });

    group('Connection state', () {
      test('isConnected is initially false', () {
        expect(chatProvider.isConnected, false);
      });

      test('connection state changes through lifecycle', () {
        // Initial state
        expect(chatProvider.isConnected, false);

        // After connecting, state would change based on socket events
        chatProvider.connectToServer(
          'http://localhost:3000',
          'john_doe',
          'general',
        );
        // Note: Connection state would change based on socket service callbacks
      });
    });
  });
}
