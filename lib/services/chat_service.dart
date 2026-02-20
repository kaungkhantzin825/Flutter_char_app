import 'api_service.dart';

class ChatService {
  final _api = ApiService();

  // Get all chats
  Future<List<dynamic>> getChats() async {
    try {
      final response = await _api.get('/chats');
      // Backend returns array directly, not wrapped in 'chats' key
      if (response.data is List) {
        return response.data as List;
      }
      return response.data['chats'] as List? ?? [];
    } catch (e) {
      throw Exception('Failed to load chats: $e');
    }
  }

  // Create new chat
  Future<Map<String, dynamic>> createChat({
    required String name,
    required bool isGroup,
    String? groupType,
    String? description,
    String? avatar,
    List<int>? members,
  }) async {
    try {
      final response = await _api.post(
        '/chats',
        data: {
          'name': name,
          'isGroup': isGroup,
          if (groupType != null) 'groupType': groupType,
          if (description != null) 'description': description,
          if (avatar != null) 'avatar': avatar,
          if (members != null) 'members': members,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to create chat: $e');
    }
  }

  // Get chat details
  Future<Map<String, dynamic>> getChatDetails(int chatId) async {
    try {
      final response = await _api.get('/chats/$chatId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load chat details: $e');
    }
  }

  // Update chat
  Future<Map<String, dynamic>> updateChat(
    int chatId, {
    String? name,
    String? avatar,
    String? description,
    bool? isPinned,
    bool? isMuted,
    bool? isArchived,
  }) async {
    try {
      final response = await _api.put(
        '/chats/$chatId',
        data: {
          if (name != null) 'name': name,
          if (avatar != null) 'avatar': avatar,
          if (description != null) 'description': description,
          if (isPinned != null) 'isPinned': isPinned,
          if (isMuted != null) 'isMuted': isMuted,
          if (isArchived != null) 'isArchived': isArchived,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update chat: $e');
    }
  }

  // Add members to group
  Future<Map<String, dynamic>> addMembers(
    int chatId,
    List<int> userIds,
  ) async {
    try {
      final response = await _api.post(
        '/chats/$chatId/members',
        data: {'userIds': userIds},
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to add members: $e');
    }
  }

  // Remove member from group
  Future<Map<String, dynamic>> removeMember(
    int chatId,
    int userId,
  ) async {
    try {
      final response = await _api.delete('/chats/$chatId/members/$userId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to remove member: $e');
    }
  }

  // Leave chat
  Future<Map<String, dynamic>> leaveChat(int chatId) async {
    try {
      final response = await _api.post('/chats/$chatId/leave');
      return response.data;
    } catch (e) {
      throw Exception('Failed to leave chat: $e');
    }
  }

  // Generate invite link
  Future<Map<String, dynamic>> generateInviteLink(int chatId) async {
    try {
      final response = await _api.post('/chats/$chatId/invite-link');
      return response.data;
    } catch (e) {
      throw Exception('Failed to generate invite link: $e');
    }
  }

  // Join chat via invite code
  Future<Map<String, dynamic>> joinChatByInvite(String inviteCode) async {
    try {
      final response = await _api.post('/chats/join/$inviteCode');
      return response.data;
    } catch (e) {
      throw Exception('Failed to join chat: $e');
    }
  }
}
