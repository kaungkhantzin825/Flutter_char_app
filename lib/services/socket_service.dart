import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/api_config.dart';
import 'auth_service.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  IO.Socket? get socket => _socket;

  // Initialize and connect to Socket.IO
  Future<void> connect() async {
    if (_socket != null && _isConnected) {
      return; // Already connected
    }

    final token = await AuthService().getToken();
    if (token == null) {
      throw Exception('No auth token found');
    }

    _socket = IO.io(
      ApiConfig.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ Socket connected');
      _isConnected = true;
    });

    _socket!.onDisconnect((_) {
      print('❌ Socket disconnected');
      _isConnected = false;
    });

    _socket!.onError((error) {
      print('❌ Socket error: $error');
    });

    _socket!.connect();
  }

  // Disconnect from Socket.IO
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
    }
  }

  // Join a chat room
  void joinChat(int chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('join chat', chatId);
      print('📥 Joined chat room: $chatId');
    }
  }

  // Send message via socket
  void sendMessage({
    required int chatId,
    required int userId,
    required String message,
    String messageType = 'text',
    String? mediaUrl,
    Map<String, dynamic>? metadata,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('send message', {
        'chatId': chatId,
        'userId': userId,
        'message': message,
        'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
        if (metadata != null) 'metadata': metadata,
      });
    }
  }

  // Listen for new messages
  void onNewMessage(Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on('new message', callback);
    }
  }

  // Send typing indicator
  void sendTyping({
    required int chatId,
    required int userId,
    required String username,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing', {
        'chatId': chatId,
        'userId': userId,
        'username': username,
      });
    }
  }

  // Stop typing indicator
  void stopTyping({
    required int chatId,
    required int userId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('stop typing', {
        'chatId': chatId,
        'userId': userId,
      });
    }
  }

  // Listen for typing indicator
  void onUserTyping(Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on('user typing', callback);
    }
  }

  // Listen for stop typing
  void onUserStopTyping(Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on('user stop typing', callback);
    }
  }

  // Update user status
  void updateStatus({
    required int userId,
    required String status,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('update status', {
        'userId': userId,
        'status': status,
      });
    }
  }

  // Listen for status changes
  void onStatusChanged(Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on('user status changed', callback);
    }
  }

  // Remove all listeners
  void removeAllListeners() {
    if (_socket != null) {
      _socket!.off('new message');
      _socket!.off('user typing');
      _socket!.off('user stop typing');
      _socket!.off('user status changed');
    }
  }
}
