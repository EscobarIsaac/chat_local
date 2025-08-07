import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000';

  static Future<List<Message>> getMessages() async {
    final response = await http.get(Uri.parse('$baseUrl/messages'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Message.fromJson(e)).toList();
    } else {
      throw Exception('Error al obtener mensajes');
    }
  }

  static Future<Message> sendMessage(String text, bool isMe, String clientId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'text': text, 'isMe': isMe, 'clientId': clientId}),
    );

    if (response.statusCode == 201) {
      return Message.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al enviar mensaje');
    }
  }

  static Future<void> deleteMessage(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/messages/$id'));
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar mensaje');
    }
  }

  static Future<void> editMessage(int id, String newText) async {
    final response = await http.put(
      Uri.parse('$baseUrl/messages/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'text': newText}),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al editar mensaje');
    }
  }
}
