import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../models/message.dart';

class SocketChatService {
  String serverUrl;
  io.Socket? _socket;

  String currentUserId = '';
  String currentUserName = '';

  final Map<String, List<Message>> _roomMessages = {};
  final Map<String, StreamController<List<Message>>> _roomControllers = {};

  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  final Map<String, Set<String>> _roomUsers = {};
  final Map<String, StreamController<List<String>>> _userControllers = {};
  final Set<String> _joinedRooms = {};

  SocketChatService({this.serverUrl = 'http://10.0.2.2:3000'}) {
    // Default uses Android emulator host to reach localhost; change as needed
  }

  /// Update server URL and reconnect on next operation.
  void setServerUrl(String url) {
    if (url.isEmpty) return;
    if (url == serverUrl) return;
    // Disconnect existing socket so _ensureSocket will recreate with new URL
    try {
      _socket?.disconnect();
    } catch (_) {}
    _socket = null;
    serverUrl = url;
  }

  void _ensureSocket() {
    if (_socket != null) return;

    _socket = io.io(serverUrl, <String, dynamic>{
      'transports': kIsWeb ? ['polling'] : ['websocket', 'polling'],
      'autoConnect': false,
      // enable reconnection attempts and tune delays
      'reconnection': true,
      'reconnectionAttempts': 999999,
      'reconnectionDelay': 1000,
    });

    _socket!.on('connect', (_) {
      // connected
      // ignore: avoid_print
      print('[SocketChatService] Socket connected to server');
      _connectionController.add(true);
    });

    _socket!.on('reconnect_attempt', (attempt) {
      // ignore: avoid_print
      print('[SocketChatService] reconnect_attempt: $attempt');
    });

    _socket!.on('reconnect', (attempt) {
      // ignore: avoid_print
      print('[SocketChatService] reconnected after attempt: $attempt');
      _connectionController.add(true);
    });

    _socket!.on('connect_error', (error) {
      // ignore: avoid_print
      print('[SocketChatService] Connection error: $error');
      _connectionController.add(false);
    });

    _socket!.on('disconnect', (_) {
      // ignore: avoid_print
      print('[SocketChatService] Socket disconnected');
      _connectionController.add(false);
    });

    _socket!.on('room_history', (data) {
      final List<dynamic> list = data as List<dynamic>;
      if (list.isEmpty) return;

      // Get room from first message or try to extract from data structure
      String room = '';
      if (list.isNotEmpty && list.first is Map) {
        final firstMsg = list.first as Map;
        room = firstMsg['room'] ?? '';
      }

      if (room.isEmpty) return;

      _roomMessages[room] =
          list
              .map((d) => Message.fromJson(Map<String, dynamic>.from(d)))
              .toList();

      // Ensure controller exists before adding
      _roomControllers.putIfAbsent(
        room,
        () => StreamController<List<Message>>.broadcast(),
      );
      _roomControllers[room]?.add(_roomMessages[room]!);
      // debug
      // ignore: avoid_print
      print(
        '[SocketChatService] room_history for $room: ${_roomMessages[room]!.length} messages',
      );
    });

    _socket!.on('new_message', (data) {
      final map = Map<String, dynamic>.from(data as Map);
      final message = Message.fromJson(map);
      final room = message.room;

      _roomMessages.putIfAbsent(room, () => []);
      _roomMessages[room]!.add(message);

      // Ensure controller exists before adding
      _roomControllers.putIfAbsent(
        room,
        () => StreamController<List<Message>>.broadcast(),
      );
      _roomControllers[room]?.add(List.unmodifiable(_roomMessages[room]!));
      // debug
      // ignore: avoid_print
      print('[SocketChatService] new_message in $room from ${message.sender}');
    });

    _socket!.on('user_list', (data) {
      // Now the server sends {room: string, users: List<string>}
      final Map<String, dynamic> payload = Map<String, dynamic>.from(
        data as Map,
      );
      final room = payload['room'] as String?;
      final List<dynamic> usersList = payload['users'] as List<dynamic>? ?? [];
      final roomUsers = List<String>.from(usersList);

      if (room != null && room.isNotEmpty) {
        // Update users for the specific room
        _roomUsers.putIfAbsent(room, () => {});
        _roomUsers[room] = roomUsers.toSet();
        // Ensure controller exists before adding
        _userControllers.putIfAbsent(
          room,
          () => StreamController<List<String>>.broadcast(),
        );
        _userControllers[room]?.add(roomUsers);
      }
      // debug
      // ignore: avoid_print
      print(
        '[SocketChatService] user_list event for room $room: ${roomUsers.length} users',
      );
    });

    _socket!.on('user_joined', (data) {
      final Map<String, dynamic> payload = Map<String, dynamic>.from(
        data as Map,
      );
      final username = payload['username'] as String?;
      // debug
      // ignore: avoid_print
      print('[SocketChatService] user_joined: $username');
    });

    _socket!.on('user_left', (data) {
      final Map<String, dynamic> payload = Map<String, dynamic>.from(
        data as Map,
      );
      final username = payload['username'] as String?;
      // debug
      // ignore: avoid_print
      print('[SocketChatService] user_left: $username');
    });

    _socket!.connect();
  }

  /// Stream of connection state updates (true = connected)
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Current connection state
  bool get isConnected => _socket?.connected ?? false;

  void setUser(String userId, String username) {
    currentUserId = userId;
    currentUserName = username;
  }

  Future<void> signOut() async {
    try {
      _socket?.emit('leave');
      _socket?.disconnect();
    } catch (_) {}
    currentUserId = '';
    currentUserName = '';
  }

  Stream<List<Message>> getMessages(String room) {
    _ensureSocket();
    _roomMessages.putIfAbsent(room, () => []);
    _roomControllers.putIfAbsent(
      room,
      () => StreamController<List<Message>>.broadcast(),
    );

    // Only join if not already joined to this room
    if (!_joinedRooms.contains(room)) {
      // If socket is already connected, emit join immediately.
      if (_socket?.connected ?? false) {
        _socket?.emit('join', {'username': currentUserName, 'room': room});
        _joinedRooms.add(room);
        // debug
        // ignore: avoid_print
        print(
          '[SocketChatService] emit join for room $room as $currentUserName',
        );
      } else {
        // Wait for connection in background, then emit join once.
        () async {
          const maxWait = Duration(seconds: 5);
          const tick = Duration(milliseconds: 200);
          var waited = Duration.zero;
          while (!(_socket?.connected ?? false) && waited < maxWait) {
            await Future.delayed(tick);
            waited += tick;
          }
          if ((_socket?.connected ?? false) && !_joinedRooms.contains(room)) {
            _socket?.emit('join', {'username': currentUserName, 'room': room});
            _joinedRooms.add(room);
            // debug
            // ignore: avoid_print
            print(
              '[SocketChatService] (delayed) emit join for room $room as $currentUserName',
            );
          } else {
            // ignore: avoid_print
            print(
              '[SocketChatService] WARN: failed to join $room because socket never connected',
            );
          }
        }();
      }
    }

    // Return a stream that first yields the current messages (so UI
    // doesn't stay in ConnectionState.waiting) and then forwards
    // subsequent controller events.
    Stream<List<Message>> _gen() async* {
      yield List.unmodifiable(_roomMessages[room]!);
      yield* _roomControllers[room]!.stream;
    }

    return _gen().asBroadcastStream();
  }

  Future<void> sendMessage({required String text, required String room}) async {
    if (text.trim().isEmpty) return;
    _ensureSocket();

    // Wait for socket to connect if not already connected
    if (!(_socket?.connected ?? false)) {
      // ignore: avoid_print
      print('[SocketChatService] Waiting for socket connection (up to 5s)...');
      const tick = Duration(milliseconds: 200);
      var waited = Duration.zero;
      const maxWait = Duration(seconds: 5);
      while (!(_socket?.connected ?? false) && waited < maxWait) {
        await Future.delayed(tick);
        waited += tick;
      }
    }

    // Check if socket is connected
    if (!(_socket?.connected ?? false)) {
      // ignore: avoid_print
      print('[SocketChatService] ERROR: Socket not connected after waiting');
      return;
    }

    // Emit to server with all required data
    final messageData = {'text': text, 'room': room};

    // ignore: avoid_print
    print('[SocketChatService] Sending message to server: $messageData');
    _socket?.emit('send_message', messageData);

    // Optimistically add the message locally so sender sees it immediately
    final msg = Message(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      sender: currentUserName,
      senderId: currentUserId,
      timestamp: DateTime.now(),
      room: room,
    );
    _roomMessages.putIfAbsent(room, () => []);
    // Ensure controller exists before adding optimistic message
    _roomControllers.putIfAbsent(
      room,
      () => StreamController<List<Message>>.broadcast(),
    );
    _roomMessages[room]!.add(msg);
    _roomControllers[room]?.add(List.unmodifiable(_roomMessages[room]!));
  }

  Stream<List<String>> getUsersInRoom(String room) {
    _ensureSocket();
    _roomUsers.putIfAbsent(room, () => {});
    _userControllers.putIfAbsent(
      room,
      () => StreamController<List<String>>.broadcast(),
    );

    // Only join if not already joined to this room
    if (!_joinedRooms.contains(room)) {
      // Mirror getMessages behavior: wait for socket connection if needed
      if (_socket?.connected ?? false) {
        _socket?.emit('join', {'username': currentUserName, 'room': room});
        _joinedRooms.add(room);
        // debug
        // ignore: avoid_print
        print(
          '[SocketChatService] emit join for room $room as $currentUserName',
        );
      } else {
        () async {
          const maxWait = Duration(seconds: 5);
          const tick = Duration(milliseconds: 200);
          var waited = Duration.zero;
          while (!(_socket?.connected ?? false) && waited < maxWait) {
            await Future.delayed(tick);
            waited += tick;
          }
          if ((_socket?.connected ?? false) && !_joinedRooms.contains(room)) {
            _socket?.emit('join', {'username': currentUserName, 'room': room});
            _joinedRooms.add(room);
            // debug
            // ignore: avoid_print
            print(
              '[SocketChatService] (delayed) emit join for room $room as $currentUserName',
            );
          } else {
            // ignore: avoid_print
            print(
              '[SocketChatService] WARN: failed to join $room because socket never connected',
            );
          }
        }();
      }
    }

    Stream<List<String>> _genUsers() async* {
      // Wait a moment for the initial user_list event from server
      await Future.delayed(const Duration(milliseconds: 100));
      yield List.unmodifiable(_roomUsers[room]!.toList());
      yield* _userControllers[room]!.stream;
    }

    return _genUsers().asBroadcastStream();
  }
}
