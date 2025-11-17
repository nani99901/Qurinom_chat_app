class ChatModel {
  final String id;
  final bool isGroupChat;
  final List participants;
  final String createdAt;
  final String updatedAt;
  final LastMessage? lastMessage;

  ChatModel({
    required this.id,
    required this.isGroupChat,
    required this.participants,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessage,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['_id'] ?? '',
      isGroupChat: json['isGroupChat'] ?? false,
      participants: json['participants'] ?? [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      lastMessage: json['lastMessage'] != null
          ? LastMessage.fromJson(json['lastMessage'])
          : null,
    );
  }

 
  String getOtherUserId(String currentUserId) {
    for (var p in participants) {
      if (p['_id'] != currentUserId) return p['_id'];
    }
    return participants.first['_id'];
  }

  
  String getOtherUserName(String currentUserId) {
    for (var p in participants) {
      if (p['_id'] != currentUserId) return p['name'] ?? 'User';
    }
    return 'User';
  }
}

class LastMessage {
  final String id;
  final String senderId;
  final String content;
  final String messageType;
  final String fileUrl;
  final String createdAt;

  LastMessage({
    required this.id,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.fileUrl,
    required this.createdAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      id: json['_id'] ?? '',
      senderId: json['senderId'] ?? '',
      content: json['content'] ?? '',
      messageType: json['messageType'] ?? 'text',
      fileUrl: json['fileUrl'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}
