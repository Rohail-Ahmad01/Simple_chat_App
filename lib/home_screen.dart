import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simplechat/screens/chat_screen.dart';
import 'package:simplechat/screens/settings_screen.dart';
import '../services/socket_chat_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _roomController = TextEditingController(
    text: 'general',
  );
  final TextEditingController _serverController = TextEditingController(
    text: 'http://10.0.2.2:3000',
  );
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _roomController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _joinChat(BuildContext context) async {
    final username = _usernameController.text.trim();
    final room = _roomController.text.trim();

    if (username.isEmpty) {
      _showError('Please enter a username');
      return;
    }

    if (room.isEmpty) {
      _showError('Please enter a room name');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firebaseService = Provider.of<SocketChatService>(
        context,
        listen: false,
      );

      // Update server URL on the service before joining
      final serverUrl = _serverController.text.trim();
      if (serverUrl.isNotEmpty) {
        firebaseService.setServerUrl(serverUrl);
      }

      // Generate a simple user ID (in a real app, use Firebase Auth)
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      firebaseService.setUser(userId, username);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(room: room, username: username),
        ),
      );
    } catch (e) {
      _showError('Failed to join: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SimpleChat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Join Chat Room',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _serverController,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _roomController,
              decoration: const InputDecoration(
                labelText: 'Room Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.chat),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _joinChat(context),
                child:
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                          'Join Chat',
                          style: TextStyle(fontSize: 16),
                        ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Note: This app uses a local Socket.IO server for real-time chat',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
