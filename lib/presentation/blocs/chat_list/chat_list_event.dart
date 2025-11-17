abstract class ChatListEvent {}

class LoadChats extends ChatListEvent {
  final String userId;
  LoadChats(this.userId);
}
