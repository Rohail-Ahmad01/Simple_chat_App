import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simplechat/models/message.dart';

void main() {
  group('Message Model Tests', () {
    const testId = 'msg_123';
    const testText = 'Hello, World!';
    const testSender = 'John Doe';
    const testSenderId = 'user_001';
    const testRoom = 'general';
    final testTimestamp = DateTime(2025, 1, 20, 10, 30, 0);

    group('Constructor', () {
      test('creates a Message instance with all required fields', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: testTimestamp,
          room: testRoom,
        );

        expect(message.id, testId);
        expect(message.text, testText);
        expect(message.sender, testSender);
        expect(message.senderId, testSenderId);
        expect(message.timestamp, testTimestamp);
        expect(message.room, testRoom);
      });
    });

    group('fromFirestore factory', () {
      test('creates a Message from Firestore data with Timestamp', () {
        final firestoreData = {
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': Timestamp.fromDate(testTimestamp),
          'room': testRoom,
        };

        final message = Message.fromFirestore(firestoreData, testId);

        expect(message.id, testId);
        expect(message.text, testText);
        expect(message.sender, testSender);
        expect(message.senderId, testSenderId);
        expect(message.room, testRoom);
      });

      test('creates a Message from Firestore data with int timestamp', () {
        final firestoreData = {
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': testTimestamp.millisecondsSinceEpoch,
          'room': testRoom,
        };

        final message = Message.fromFirestore(firestoreData, testId);

        expect(message.id, testId);
        expect(message.text, testText);
      });

      test('creates a Message from Firestore data with string timestamp', () {
        final firestoreData = {
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': testTimestamp.toIso8601String(),
          'room': testRoom,
        };

        final message = Message.fromFirestore(firestoreData, testId);

        expect(message.id, testId);
        expect(message.text, testText);
      });

      test('handles missing fields with default values', () {
        final firestoreData = {'timestamp': Timestamp.now()};

        final message = Message.fromFirestore(firestoreData, testId);

        expect(message.id, testId);
        expect(message.text, '');
        expect(message.sender, 'Unknown');
        expect(message.senderId, '');
        expect(message.room, 'general');
      });

      test('defaults to current DateTime when timestamp is invalid', () {
        final firestoreData = {
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': null,
          'room': testRoom,
        };

        final message = Message.fromFirestore(firestoreData, testId);

        expect(message.timestamp, isNotNull);
        expect(
          message.timestamp.isAfter(
            DateTime.now().subtract(Duration(seconds: 1)),
          ),
          true,
        );
      });
    });

    group('fromJson factory', () {
      test('creates a Message from JSON data with int timestamp', () {
        final jsonData = {
          'id': testId,
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': testTimestamp.millisecondsSinceEpoch,
          'room': testRoom,
        };

        final message = Message.fromJson(jsonData);

        expect(message.id, testId);
        expect(message.text, testText);
        expect(message.sender, testSender);
        expect(message.senderId, testSenderId);
        expect(message.room, testRoom);
      });

      test('creates a Message from JSON data with string timestamp', () {
        final jsonData = {
          'id': testId,
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': testTimestamp.toIso8601String(),
          'room': testRoom,
        };

        final message = Message.fromJson(jsonData);

        expect(message.id, testId);
        expect(message.text, testText);
      });

      test('generates id if not provided in JSON', () {
        final jsonData = {
          'text': testText,
          'sender': testSender,
          'senderId': testSenderId,
          'timestamp': testTimestamp.millisecondsSinceEpoch,
          'room': testRoom,
        };

        final message = Message.fromJson(jsonData);

        expect(message.id, isNotEmpty);
        expect(message.id.startsWith('msg_'), true);
      });

      test('handles missing fields with default values in JSON', () {
        final jsonData = {'timestamp': testTimestamp.millisecondsSinceEpoch};

        final message = Message.fromJson(jsonData);

        expect(message.text, '');
        expect(message.sender, 'Unknown');
        expect(message.senderId, '');
        expect(message.room, 'general');
      });
    });

    group('toFirestore method', () {
      test('converts Message to Firestore map correctly', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: testTimestamp,
          room: testRoom,
        );

        final firestoreMap = message.toFirestore();

        expect(firestoreMap['text'], testText);
        expect(firestoreMap['sender'], testSender);
        expect(firestoreMap['senderId'], testSenderId);
        expect(firestoreMap['room'], testRoom);
        expect(firestoreMap['timestamp'], isA<Timestamp>());
      });
    });

    group('formattedTime getter', () {
      test('returns time in HH:mm format', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: DateTime(2025, 1, 20, 9, 5, 0),
          room: testRoom,
        );

        expect(message.formattedTime, '09:05');
      });

      test('pads hour and minute with leading zeros', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: DateTime(2025, 1, 20, 1, 2, 0),
          room: testRoom,
        );

        expect(message.formattedTime, '01:02');
      });
    });

    group('formattedDate getter', () {
      test('returns date in DD/MM/YYYY format', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: DateTime(2025, 1, 5, 10, 30, 0),
          room: testRoom,
        );

        expect(message.formattedDate, '05/01/2025');
      });

      test('pads day and month with leading zeros', () {
        final message = Message(
          id: testId,
          text: testText,
          sender: testSender,
          senderId: testSenderId,
          timestamp: DateTime(2025, 3, 9, 10, 30, 0),
          room: testRoom,
        );

        expect(message.formattedDate, '09/03/2025');
      });
    });
  });
}
