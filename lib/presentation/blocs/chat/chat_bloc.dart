import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat_app/data/models/message_model.dart';
import 'package:qurinom_chat_app/data/repositories/chat_repository.dart';
import 'package:qurinom_chat_app/data/services/socket_service.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;
  final SocketService socketService;
  final String? token;

  ChatBloc({required this.repository, required this.socketService, this.token}) : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<IncomingMessageEvent>(_onIncomingMessage);
  }

  Future<void> _onLoadMessages(LoadMessages event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    try {
      final msgs = await repository.fetchMessages(event.chatId);
      
      socketService.onMessage((data) {
        
        if (data != null) {
          try {
            final msg = MessageModel.fromJson(Map<String, dynamic>.from(data));
            add(IncomingMessageEvent(msg));
          } catch (_) {}
        }
      });
      emit(ChatLoaded(msgs));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendMessage(SendMessageEvent event, Emitter<ChatState> emit) async {
    if (state is ChatLoaded) {
      final current = List<MessageModel>.from((state as ChatLoaded).messages);
      current.add(event.message);
      emit(ChatLoaded(current));
    }
    try {
      await repository.sendMessage(event.message.toJson(), token: token);
      socketService.sendMessage(event.message.toJson());
    } catch (e) {
      
    }
  }

  Future<void> _onIncomingMessage(IncomingMessageEvent event, Emitter<ChatState> emit) async {
    if (state is ChatLoaded) {
      final current = List<MessageModel>.from((state as ChatLoaded).messages);
      current.add(event.message);
      emit(ChatLoaded(current));
    } else {
      emit(ChatLoaded([event.message]));
    }
  }
}
