import 'dart:async';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'models/message.dart';
import 'services/api_service.dart';

void main() {
  runApp(const ChatApp());
}

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat Local App',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _themeMode,
      home: ChatScreen(onToggleTheme: _toggleTheme),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const ChatScreen({super.key, required this.onToggleTheme});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Message> _messages = [];
  String clientId = '';
  Message? _editingMessage;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    clientId = html.window.localStorage['client_id'] ?? DateTime.now().millisecondsSinceEpoch.toString();
    html.window.localStorage['client_id'] = clientId;
    _loadMessages();
    _syncTimer = Timer.periodic(const Duration(seconds: 2), (_) => _loadMessages());
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final messages = await ApiService.getMessages();

    for (var m in messages) {
      if (m.text.trim().toLowerCase() == 'hola') {
        m.text = '¡Bienvenido!';
      } else if (m.text.trim() == 'Hola :)') {
        m.text = '¡Qué gusto verte!';
      }
    }

    setState(() {
      _messages = messages;
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (_editingMessage != null) {
      await ApiService.editMessage(_editingMessage!.id, text);
      _editingMessage = null;
    } else {
      await ApiService.sendMessage(text, true, clientId);
    }

    _controller.clear();
    _loadMessages();
  }

  Future<void> _deleteMessage(int id) async {
    await ApiService.deleteMessage(id);
    _loadMessages();
  }

  void _startEditing(Message message) {
    setState(() {
      _editingMessage = message;
      _controller.text = message.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorMe = Colors.lightBlue.shade300;
    final colorOther = Colors.lightBlue.shade100;

    return Scaffold(
      backgroundColor: const Color(0xFFEAE6F2), // Fondo lavanda claro
      appBar: AppBar(
        title: const Text('Chat Local App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                final isMe = message.clientId == clientId;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: isMe ? () => _startEditing(message) : null,
                    child: Dismissible(
                      key: Key(message.id.toString()),
                      direction: isMe ? DismissDirection.endToStart : DismissDirection.none,
                      onDismissed: (_) => _deleteMessage(message.id),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isMe ? colorMe : colorOther,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(isMe ? 20 : 0),
                            bottomRight: Radius.circular(isMe ? 0 : 20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: Text(
                          message.text,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Escribe tu mensaje...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: _sendMessage,
                  shape: const CircleBorder(),
                  backgroundColor: colorMe,
                  child: Icon(
                    _editingMessage != null ? Icons.edit : Icons.send,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
