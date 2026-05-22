import 'dart:io';
import 'dart:convert';
import '../models/message_model.dart';

class WifiService {
  static const int port = 8080; // Choose a port
  ServerSocket? server;
  Socket? client;

  Future<void> startServer(Function(Message) onMessageReceived) async {
    server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    server!.listen((Socket socket) {
      socket.listen((data) {
        String jsonString = utf8.decode(data);
        Map<String, dynamic> json = jsonDecode(jsonString);
        Message message = Message.fromJson(json);
        onMessageReceived(message);
      });
    });
  }

  Future<void> connectToPeer(String ip, Function(Message) onMessageReceived) async {
    client = await Socket.connect(ip, port);
    client!.listen((data) {
      String jsonString = utf8.decode(data);
      Map<String, dynamic> json = jsonDecode(jsonString);
      Message message = Message.fromJson(json);
      onMessageReceived(message);
    });
  }

  Future<void> sendMessage(Message message) async {
    if (client != null) {
      String jsonMessage = jsonEncode(message.toJson());
      client!.write(jsonMessage);
    }
  }

  void dispose() {
    server?.close();
    client?.close();
  }
}