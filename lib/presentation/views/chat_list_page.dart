import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat_app/presentation/blocs/chat_list/chat_list_bloc.dart';
import 'package:qurinom_chat_app/presentation/blocs/chat_list/chat_list_event.dart';
import 'package:qurinom_chat_app/presentation/blocs/chat_list/chat_list_state.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/services/api_service.dart';
import '../viewmodels/chats_viewmodels.dart';
import '../../core/constants.dart';
import 'chat_page.dart';
import '../../core/token_storage.dart';
import '../../data/services/socket_service.dart';
import 'package:qurinom_chat_app/presentation/views/login.dart';

class ChatListPage extends StatefulWidget {
  final String userId;
  final String token;

  const ChatListPage({super.key, required this.userId, required this.token});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  late ChatListBloc bloc;

  @override
  void initState() {
    super.initState();
    bloc = ChatListBloc(repository: ChatRepository(api: ApiService()));

    // Load chats on start
    bloc.add(LoadChats(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "Chats",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding:  EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppConstants.appPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.logout,
                color: AppConstants.appPrimary,
                size: 20,
              ),
            ),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title:  Center(child: Text('Logout')),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                        SizedBox(width: 20,),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.appPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child:  Text(
                            'Logout',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await TokenStorage.clear();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => LoginPage()),
                    (route) => false,
                  );
                }
              }
            },
          ),
         SizedBox(width: 8),
        ],
      ),
      body: BlocProvider.value(
        value: bloc,
        child: BlocBuilder<ChatListBloc, ChatListState>(
          builder: (context, state) {
            if (state is ChatListLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppConstants.appPrimary),
                    SizedBox(height: 16),
                    Text(
                      'Loading chats...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            if (state is ChatListError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                      ),
                     SizedBox(height: 16),
                     Text(
                        "Oops! Something went wrong",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.appPrimary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          bloc.add(LoadChats(widget.userId));
                        },
                        icon: Icon(Icons.refresh, color: Colors.white),
                        label: Text(
                          'Try Again',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is ChatListLoaded) {
              final chats = [...state.chats];
              chats.sort((a, b) {
                final ad = DateTime.tryParse(a.lastMessage?.createdAt ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
                final bd = DateTime.tryParse(b.lastMessage?.createdAt ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
                return bd.compareTo(ad);
              });

              if (chats.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppConstants.appPrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: AppConstants.appPrimary.withOpacity(0.6),
                        ),
                      ),
                      SizedBox(height: 24),
                      Text(
                        "No chats yet",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Start a conversation to see it here",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppConstants.appPrimary,
                onRefresh: () async {
                  bloc.add(LoadChats(widget.userId));
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: chats.length,
                  itemBuilder: (context, i) {
                    final chat = chats[i];

                    final name = chat.getOtherUserName(widget.userId);
                    final otherUserId = chat.getOtherUserId(widget.userId);
                    final lastMessage = chat.lastMessage?.content ?? '';
                    final isMine = (chat.lastMessage?.senderId ?? '') == widget.userId;
                    final displayMessage = lastMessage.isEmpty
                        ? 'No messages'
                        : (isMine ? 'You: ' : '') + lastMessage;
                    final timeStr =
                        chat.lastMessage?.createdAt.split("T")[0] ?? '';

                    return Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppConstants.appPrimary,
                                AppConstants.appPrimary.withOpacity(0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppConstants.appPrimary.withOpacity(0.3),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : "?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            displayMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (timeStr.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppConstants.appPrimary.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  timeStr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppConstants.appPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        onTap: () async {
                          final viewModel = ChatViewModel(
                            chatId: chat.id,
                            otherUserId: otherUserId,
                            chatName: name,
                          );

                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                viewModel: viewModel,
                                token: widget.token,
                              ),
                            ),
                          );
                          if (mounted) {
                            bloc.add(LoadChats(widget.userId));
                          }
                        },
                      ),
                    );
                  },
                ),
              );
            }

            return SizedBox();
          },
        ),
      ),
    );
  }
}
