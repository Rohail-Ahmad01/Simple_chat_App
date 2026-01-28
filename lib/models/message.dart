import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String text;
  final String sender;
  final String senderId;
  final DateTime timestamp;
  final String room;

  Message({
    required this.id,
    required this.text,
    required this.sender,
    required this.senderId,
    required this.timestamp,
    required this.room,
  });

  factory Message.fromFirestore(Map<String, dynamic> data, String id) {
    final ts = data['timestamp'];
    DateTime parsedTs;

    if (ts is Timestamp) {
      parsedTs = ts.toDate();
    } else if (ts is int) {
      parsedTs = DateTime.fromMillisecondsSinceEpoch(ts);
    } else if (ts is String) {
      parsedTs = DateTime.tryParse(ts) ?? DateTime.now();
    } else if (ts is DateTime) {
      parsedTs = ts;
    } else {
      parsedTs = DateTime.now();
    }

    return Message(
      id: id,
      text: data['text'] ?? '',
      sender: data['sender'] ?? 'Unknown',
      senderId: data['senderId'] ?? '',
      timestamp: parsedTs,
      room: data['room'] ?? 'general',
    );
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    final ts = json['timestamp'];
    DateTime parsedTs;

    if (ts is int) {
      parsedTs = DateTime.fromMillisecondsSinceEpoch(ts);
    } else if (ts is String) {
      parsedTs = DateTime.tryParse(ts) ?? DateTime.now();
    } else if (ts is DateTime) {
      parsedTs = ts;
    } else {
      parsedTs = DateTime.now();
    }

    return Message(
      id: json['id'] ?? 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: json['text'] ?? '',
      sender: json['sender'] ?? 'Unknown',
      senderId: json['senderId'] ?? '',
      timestamp: parsedTs,
      room: json['room'] ?? 'general',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'sender': sender,
      'senderId': senderId,
      // ✅ Safe handling: ensure timestamp is not null
      'timestamp': Timestamp.fromDate(timestamp),
      'room': room,
    };
  }

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDate {
    return '${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year}';
  }
}
