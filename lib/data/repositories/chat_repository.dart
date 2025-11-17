import '../services/api_service.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final ApiService api;

  ChatRepository({required this.api});

  Future<List<ChatModel>> fetchChats(String userId) async {
    final res = await api.getChats(userId);
    if (res.statusCode == 200) {
      // print(res.data);
      final list = res.data as List;
      return list.map((e) => ChatModel.fromJson(e)).toList();
    }
    throw Exception('Failed to fetch chats');
  }

  Future<List<MessageModel>> fetchMessages(String chatId) async {
    final res = await api.getMessages(chatId);
    if (res.statusCode == 200) {
      final data = res.data as List;
      return data.map((e) => MessageModel.fromJson(e)).toList();
    }
    throw Exception('Failed to fetch messages');
  }

  Future<void> sendMessage(Map<String, dynamic> message, {String? token}) async {
    final res = await api.sendMessage(message, token: token);
    if (res.statusCode == 200 || res.statusCode == 201) return;
    throw Exception('Send message failed');
  }
}
