import 'api_service.dart';

class MessageService {
  final _api = ApiService();

  // Get messages for a chat
  Future<List<dynamic>> getMessages(
    int chatId, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _api.get(
        '/messages/$chatId',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );
      // Backend returns array directly, not wrapped in 'messages' key
      if (response.data is List) {
        return response.data as List;
      }
      return response.data['messages'] as List? ?? [];
    } catch (e) {
      throw Exception('Failed to load messages: $e');
    }
  }

  // Send message
  Future<Map<String, dynamic>> sendMessage({
    required int chatId,
    required String message,
    String messageType = 'text',
    String? mediaUrl,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _api.post(
        '/messages/$chatId',
        data: {
          'message': message,
          'messageType': messageType,
          if (mediaUrl != null) 'mediaUrl': mediaUrl,
          if (metadata != null) 'metadata': metadata,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Mark messages as read
  Future<Map<String, dynamic>> markAsRead(int chatId) async {
    try {
      final response = await _api.put('/messages/$chatId/read');
      return response.data;
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  // Edit message
  Future<Map<String, dynamic>> editMessage(
    int messageId,
    String newMessage,
  ) async {
    try {
      final response = await _api.put(
        '/messages/$messageId',
        data: {'message': newMessage},
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to edit message: $e');
    }
  }

  // Delete message
  Future<Map<String, dynamic>> deleteMessage(int messageId) async {
    try {
      final response = await _api.delete('/messages/$messageId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }
}
