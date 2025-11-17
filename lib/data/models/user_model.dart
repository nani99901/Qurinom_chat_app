// lib/data/models/user_model.dart

class UserModel {
  final String id;
  final String token;
  final String role;

  UserModel({required this.id, required this.token, required this.role});

  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'] ?? json['data']?['token'] ?? '';
    final user = json['user'] ?? json['data']?['user'] ?? json;
    final id = user['_id']?.toString() ?? user['id']?.toString() ?? '';
    final role = user['role'] ?? '';
    return UserModel(id: id, token: token, role: role);
  }

  
  factory UserModel.fromLoginJson(Map<String, dynamic> json) {
    return UserModel.fromJson(json);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'token': token,
        'role': role,
      };
}
