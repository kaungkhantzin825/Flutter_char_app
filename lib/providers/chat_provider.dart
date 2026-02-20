import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/chat_service.dart';
import '../services/message_service.dart';
import '../services/socket_service.dart';
import '../services/auth_service.dart';
import '../models/chat_group.dart';
import '../models/message.dart';
import '../models/group_type.dart';

// Provider for chat list
final chatListProvider = StateNotifierProvider<ChatListNotifier, AsyncValue<List<ChatGroup>>>((ref) {
  return ChatListNotifier();
});

// Provider for messages in a specific chat
final chatMessagesProvider = StateNotifierProvider.family<ChatMessagesNotifier, AsyncValue<List<Message>>, String>(
  (ref, chatId) => ChatMessagesNotifier(chatId),
);

// Provider for Socket.IO service
final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService();
});

class ChatListNotifier extends StateNotifier<AsyncValue<List<ChatGroup>>> {
  final _chatService = ChatService();
  
  ChatListNotifier() : super(const AsyncValue.loading()) {
    loadChats();
  }

  Future<void> loadChats() async {
    state = const AsyncValue.loading();
    try {
      final chatsData = await _chatService.getChats();
      final chats = chatsData.map((chatJson) => _mapChatFromJson(chatJson)).toList();
      state = AsyncValue.data(chats);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createChat({
    required String name,
    required bool isGroup,
    required String groupType,
    String? description,
    String? avatar,
    List<int>? members,
  }) async {
    try {
      await _chatService.createChat(
        name: name,
        isGroup: isGroup,
        groupType: groupType,
        description: description,
        avatar: avatar,
        members: members,
      );
      await loadChats(); // Reload chats after creation
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateChat(
    int chatId, {
    String? name,
    String? avatar,
    String? description,
    bool? isPinned,
    bool? isMuted,
    bool? isArchived,
  }) async {
    try {
      await _chatService.updateChat(
        chatId,
        name: name,
        avatar: avatar,
        description: description,
        isPinned: isPinned,
        isMuted: isMuted,
        isArchived: isArchived,
      );
      await loadChats();
    } catch (e) {
      rethrow;
    }
  }

  Future<String> generateInviteLink(int chatId) async {
    try {
      final result = await _chatService.generateInviteLink(chatId);
      return result['inviteLink'] ?? '';
    } catch (e) {
      rethrow;
    }
  }

  ChatGroup _mapChatFromJson(Map<String, dynamic> json) {
    // Map group_type string to GroupType enum
    GroupType groupType = GroupType.general;
    final typeStr = json['group_type']?.toString().toLowerCase() ?? 'general';
    switch (typeStr) {
      case 'ecommerce':
        groupType = GroupType.ecommerce;
        break;
      case 'movies':
        groupType = GroupType.movies;
        break;
      case 'jobs':
        groupType = GroupType.jobs;
        break;
      case 'videos':
        groupType = GroupType.videos;
        break;
      case 'live_events':
      case 'liveevents':
        groupType = GroupType.liveEvents;
        break;
      default:
        groupType = GroupType.general;
    }

    // Get member count from members array
    final members = json['members'] as List?;
    final memberCount = members?.length ?? 0;

    // Parse unread_count safely (can be string or int)
    int unreadCount = 0;
    if (json['unread_count'] != null) {
      if (json['unread_count'] is int) {
        unreadCount = json['unread_count'] as int;
      } else if (json['unread_count'] is String) {
        unreadCount = int.tryParse(json['unread_count']) ?? 0;
      }
    }

    return ChatGroup(
      id: json['id'].toString(),
      name: json['name'] ?? 'Unnamed Chat',
      description: json['description'] ?? '',
      type: groupType,
      avatarUrl: json['avatar'] ?? '💬',
      memberCount: memberCount,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      isPinned: json['is_pinned'] ?? false,
      unreadCount: unreadCount,
      messages: [], // Messages loaded separately
      inviteLink: null,
    );
  }
}

class ChatMessagesNotifier extends StateNotifier<AsyncValue<List<Message>>> {
  final String chatId;
  final _messageService = MessageService();
  final _socketService = SocketService();

  ChatMessagesNotifier(this.chatId) : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadMessages();
    _setupSocketListeners();
  }

  Future<void> loadMessages() async {
    state = const AsyncValue.loading();
    try {
      final chatIdInt = int.parse(chatId);
      final messagesData = await _messageService.getMessages(chatIdInt);
      final messages = messagesData.map((msgJson) => _mapMessageFromJson(msgJson)).toList();
      state = AsyncValue.data(messages);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void _setupSocketListeners() {
    // Listen for new messages via Socket.IO
    _socketService.onNewMessage((data) {
      final messageChatId = data['chat_id'].toString();
      if (messageChatId == chatId) {
        final newMessage = _mapMessageFromJson(data);
        state.whenData((messages) {
          state = AsyncValue.data([...messages, newMessage]);
        });
      }
    });
  }

  Future<void> sendMessage({
    required String content,
    required String messageType,
    String? mediaUrl,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final userId = await AuthService().getUserIdInt();
      if (userId == null) throw Exception('User not logged in');

      final chatIdInt = int.parse(chatId);

      // Send via Socket.IO for real-time delivery
      _socketService.sendMessage(
        chatId: chatIdInt,
        userId: userId,
        message: content,
        messageType: messageType,
        mediaUrl: mediaUrl,
        metadata: metadata,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsRead() async {
    try {
      final chatIdInt = int.parse(chatId);
      await _messageService.markAsRead(chatIdInt);
    } catch (e) {
      // Silently fail
    }
  }

  Message _mapMessageFromJson(Map<String, dynamic> json) {
    // Map message_type to MessageType enum
    MessageType messageType = MessageType.text;
    final typeStr = json['message_type']?.toString().toLowerCase() ?? 'text';
    switch (typeStr) {
      case 'product':
        messageType = MessageType.product;
        break;
      case 'movie':
        messageType = MessageType.movie;
        break;
      case 'job':
        messageType = MessageType.job;
        break;
      case 'video':
        messageType = MessageType.video;
        break;
      case 'live_event':
      case 'liveevent':
        messageType = MessageType.liveEvent;
        break;
      default:
        messageType = MessageType.text;
    }

    return Message(
      id: json['id'].toString(),
      senderId: json['user_id'].toString(),
      senderName: json['full_name'] ?? json['username'] ?? 'Unknown',
      senderAvatar: json['avatar'] ?? '👤',
      content: json['message'] ?? '',
      type: messageType,
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  void dispose() {
    _socketService.removeAllListeners();
    super.dispose();
  }
}
