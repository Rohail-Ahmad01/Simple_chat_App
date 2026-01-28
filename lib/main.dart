import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'screens/chat_screen.dart';
import 'services/socket_chat_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (_) => SocketChatService(),
      child: MaterialApp(
        title: 'SimpleChat for line',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const HomeScreen(),
        routes: {
          '/chat': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map;
            return ChatScreen(room: args['room'], username: args['username']);
          },
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
