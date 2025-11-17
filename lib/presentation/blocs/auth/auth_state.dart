import 'package:qurinom_chat_app/data/models/user_model.dart';

// import '../../data/models/user_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  AuthAuthenticated(this.user);
}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}
