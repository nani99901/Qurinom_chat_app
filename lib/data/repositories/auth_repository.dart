import '../services/api_service.dart';
// import '../models/user_model.dart';
import 'package:qurinom_chat_app/data/models/user_model.dart';


class AuthRepository {
  final ApiService api;

  AuthRepository({required this.api});

  Future<UserModel> login(String email, String password, String role) async {
    final res = await api.login(email, password, role);
    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = res.data;
      return UserModel.fromLoginJson(data);
    }
    throw Exception('Login failed: ${res.statusCode} ${res.statusMessage}');
  }
}
