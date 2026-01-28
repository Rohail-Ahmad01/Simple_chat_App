import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/socket_chat_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = Provider.of<SocketChatService>(context, listen: false);
    _controller = TextEditingController(text: service.serverUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<SocketChatService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Server URL', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'http://10.0.2.2:3000 or http://192.168.x.x:3000',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    final url = _controller.text.trim();
                    if (url.isNotEmpty) {
                      service.setServerUrl(url);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    _controller.text = 'http://10.0.2.2:3000';
                  },
                  child: const Text('Reset Default'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
