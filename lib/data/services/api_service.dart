import 'package:dio/dio.dart';
import '../../core/constants.dart';

class ApiService {
  final Dio dioCall;

  ApiService({Dio? dio}) : dioCall = dio ?? Dio() {
    dioCall.options.baseUrl = AppConstants.baseUrl;
    dioCall.options.connectTimeout = const Duration(seconds: 10);
    dioCall.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<Response> login(String email, String password, String role) async {
    final body = {"email": email, "password": password, "role": role};
    return dioCall.post('/user/login', data: body);
  }

  Future<Response> getChats(String userId) async {
    return dioCall.get('/chats/user-chats/$userId');
  }

  Future<Response> getMessages(String chatId) async {
    return dioCall.get('/messages/get-messagesformobile/$chatId');
  }

  Future<Response> sendMessage(Map<String, dynamic> body, {String? token}) async {
    if (token != null) {
      dioCall.options.headers['Authorization'] = 'Bearer $token';
    }
    return dioCall.post('/messages/sendMessage', data: body);
  }
}
