import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'chat_screen.dart';
import '../providers/chat_provider.dart';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => UsernameScreenState();
}

class UsernameScreenState extends State<UsernameScreen> {
  final _usernameController = TextEditingController();
  final _roomController = TextEditingController(text: 'gafshap');
  final _serverUrlController = TextEditingController(
    text: 'http://localhost:5000',
  );

  @override
  void dispose() {
    _usernameController.dispose();
    _roomController.dispose();
    _serverUrlController.dispose();
    super.dispose();
  }

  void _joinChat(BuildContext context) {
    final username = _usernameController.text.trim();
    final room = _roomController.text.trim();
    final serverUrl = _serverUrlController.text.trim();

    if (username.isEmpty || room.isEmpty || serverUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    // Validate username: alphanumeric only
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(username)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username must be alphanumeric')),
      );
      return;
    }

    // Connect to the server and navigate to chat screen
    Provider.of<ChatProvider>(context, listen: false).connectToServer(
      ///chatprovider create error
      serverUrl,
      username,
      room,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(room: room, username: username),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Join Chat')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              autofocus: true,
              textCapitalization: TextCapitalization.none,
            ),
            SizedBox(height: 20),
            TextField(
              controller: _roomController,
              decoration: InputDecoration(
                labelText: 'Room (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.chat),
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _serverUrlController,
              decoration: InputDecoration(
                labelText: 'Server URL',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => _joinChat(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Join Chat'),
            ),
          ],
        ),
      ),
    );
  }
}
