import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  io.Socket? _socket;
  io.Socket get socket => _socket!;

  bool get isConnected => _socket?.connected ?? false;

  void connect(String serverUrl) {
    _socket = io.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    // Do not call connect here so callers can register event handlers
    // before the socket actually connects. Call `start()` to connect.
  }

  void start() {
    _socket?.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void onConnect(void Function() handler) {
    _socket?.on('connect', (_) => handler());
  }

  void onDisconnect(void Function() handler) {
    _socket?.on('disconnect', (_) => handler());
  }

  void onError(void Function(dynamic error) handler) {
    _socket?.on('error', (error) => handler(error));
  }

  void onJoined(void Function(dynamic data) handler) {
    _socket?.on('user_joined', (data) => handler(data));
  }

  void onLeft(void Function(dynamic data) handler) {
    _socket?.on('user_left', (data) => handler(data));
  }

  void onNewMessage(void Function(dynamic data) handler) {
    _socket?.on('new_message', (data) => handler(data));
  }

  void onUserList(void Function(dynamic data) handler) {
    _socket?.on('user_list', (data) => handler(data));
  }

  void emitJoin(String username, String room) {
    _socket?.emit('join', {'username': username, 'room': room});
  }

  void emitSendMessage(String message) {
    _socket?.emit('send_message', {'text': message});
  }

  void emitLeave() {
    _socket?.emit('leave');
  }
}
