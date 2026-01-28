import 'package:flutter/cupertino.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  final SocketService _socketService = SocketService();
  final List<Message> _messages = [];
  final List<User> _users = [];
  String? _currentUser;
  String? _currentRoom;
  bool _isConnected = false;

  List<Message> get messages => _messages;
  List<User> get users => _users;
  String? get currentUser => _currentUser;
  String? get currentRoom => _currentRoom;
  bool get isConnected => _isConnected;

  void connectToServer(String serverUrl, String username, String room) {
    _currentUser = username;
    _currentRoom = room;

    _socketService.connect(serverUrl);

    _socketService.onConnect(() {
      _isConnected = true;
      _socketService.emitJoin(username, room);
      notifyListeners();
    });

    _socketService.onDisconnect(() {
      _isConnected = false;
      notifyListeners();
    });

    _socketService.onError((error) {
      debugPrint('Socket error: $error');
    });

    _socketService.onJoined((data) {
      // When a user joins, we receive the user list and a system message
      final joinedUsers =
          (data['users'] as List).map((user) => User.fromJson(user)).toList();
      _users.clear();
      _users.addAll(joinedUsers);
      _messages.add(
        Message(
          id: 'system_${DateTime.now().millisecondsSinceEpoch}',
          text: '${data['username']} joined the chat',
          sender: 'System',
          senderId: '',
          timestamp: DateTime.now(),
          room: '',
        ),
      );
      notifyListeners();
    });

    _socketService.onLeft((data) {
      final leftUsers =
          (data['users'] as List).map((user) => User.fromJson(user)).toList();
      _users.clear();
      _users.addAll(leftUsers);
      _messages.add(
        Message(
          id: 'system_${DateTime.now().millisecondsSinceEpoch}',
          text: '${data['username']} left the chat',
          sender: 'System',
          senderId: '',
          timestamp: DateTime.now(),
          room: '',
        ),
      );
      notifyListeners();
    });

    _socketService.onNewMessage((data) {
      _messages.add(Message.fromJson(data)); // fromjson create error
      notifyListeners();
    });

    _socketService.onUserList((data) {
      final listUsers =
          (data as List).map((user) => User.fromJson(user)).toList();
      _users.clear();
      _users.addAll(listUsers);
      notifyListeners();
    });

    // Start the socket after handlers are registered to avoid missing events
    _socketService.start();
  }

  void sendMessage(String text) {
    if (text.isNotEmpty) {
      _socketService.emitSendMessage(text);
    }
  }

  void disconnect() {
    _socketService.emitLeave();
    _socketService.disconnect();
    _messages.clear();
    _users.clear();
    _currentUser = null;
    _currentRoom = null;
    _isConnected = false;
    notifyListeners();
  }
}
