import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../core/constants.dart';

typedef MessageCallback = void Function(dynamic data);

class SocketService {
  IO.Socket? socket;

  void connect({required String token, required String userId}) {
    
    socket = IO.io(
      AppConstants.baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setQuery({'token': token, 'userId': userId})
          .disableAutoConnect()
          .build(),
    );

    socket?.connect();

    socket?.onConnect((_) {
      // optional join event — server-specific
      socket?.emit('join', userId);
      print('socket connected');
    });

    socket?.onDisconnect((_) => print('socket disconnected'));
  }

  void onMessage(MessageCallback cb) {
    socket?.on('message', cb);
  }

  void sendMessage(Map<String, dynamic> message) {
    socket?.emit('message', message);
  }

  void dispose() {
    socket?.dispose();
    socket = null;
  }
}
