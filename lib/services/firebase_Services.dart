import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String currentUserId = '';
  String currentUserName = '';

  void setUser(String userId, String username) {
    currentUserId = userId;
    currentUserName = username;
  }

  Future<void> signOut() async {
    currentUserId = '';
    currentUserName = '';
  }

  Stream<List<Message>> getMessages(String room) {
    return _firestore
        .collection('messages')
        .where('room', isEqualTo: room)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Message.fromFirestore(data, doc.id);
      }).toList();
    });
  }

  Future<void> sendMessage({
    required String text,
    required String room,
  }) async {
    if (text.trim().isEmpty ||
        currentUserName.isEmpty ||
        currentUserId.isEmpty) {
      return;
    }

    final message = Message(
      id: '',
      text: text.trim(),
      sender: currentUserName,
      senderId: currentUserId,
      timestamp: DateTime.now(),
      room: room,
    );

    await _firestore.collection('messages').add(message.toFirestore());
  }

  Stream<List<String>> getUsersInRoom(String room) {
    return _firestore
        .collection('messages')
        .where('room', isEqualTo: room)
        .snapshots()
        .map((snapshot) {
      final users = <String>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final sender = data['sender'] as String?;
        if (sender != null && sender.isNotEmpty) {
          users.add(sender);
        }
      }
      return users.toList();
    });
  }
}
