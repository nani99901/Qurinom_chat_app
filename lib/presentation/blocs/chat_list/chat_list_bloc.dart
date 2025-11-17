import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat_app/data/repositories/chat_repository.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRepository repository;

  ChatListBloc({required this.repository}) : super(ChatListInitial()) {
    on<LoadChats>(loadingChats);
  }

  Future<void> loadingChats(LoadChats event, Emitter<ChatListState> emit) async {
    emit(ChatListLoading());
    try {
      final chats = await repository.fetchChats(event.userId);
      emit(ChatListLoaded(chats));
    } catch (e) {
      emit(ChatListError(e.toString()));
    }
  }
}
