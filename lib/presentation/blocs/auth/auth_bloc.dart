import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat_app/core/token_storage.dart';
import 'package:qurinom_chat_app/data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<LoginRequested>(onLogin);
    on<LogoutRequested>(onLogout);
  }

  Future<void> onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await authRepository.login(event.email, event.password, event.role);
      await TokenStorage.saveAuth(user.token, user.id, user.role);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    await TokenStorage.clear();
    emit(AuthInitial());
  }
}
