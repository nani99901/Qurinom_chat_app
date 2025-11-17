import 'package:qurinom_chat_app/data/models/message_model.dart';

abstract class ChatEvent {}

class LoadMessages extends ChatEvent {
  final String chatId;
  LoadMessages(this.chatId);
}

class SendMessageEvent extends ChatEvent {
  final MessageModel message;
  SendMessageEvent(this.message);
}

class IncomingMessageEvent extends ChatEvent {
  final MessageModel message;
  IncomingMessageEvent(this.message);
}
