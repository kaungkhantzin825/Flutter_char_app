import 'api_service.dart';

class CallService {
  final _api = ApiService();

  // Get call history
  Future<List<dynamic>> getCallHistory() async {
    try {
      final response = await _api.get('/calls');
      return response.data['calls'] as List;
    } catch (e) {
      throw Exception('Failed to load call history: $e');
    }
  }

  // Initiate call
  Future<Map<String, dynamic>> initiateCall({
    required int receiverId,
    int? chatId,
    required String callType, // 'voice' or 'video'
  }) async {
    try {
      final response = await _api.post(
        '/calls',
        data: {
          'receiverId': receiverId,
          if (chatId != null) 'chatId': chatId,
          'callType': callType,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to initiate call: $e');
    }
  }

  // Update call status
  Future<Map<String, dynamic>> updateCall({
    required int callId,
    String? callStatus,
    int? duration,
  }) async {
    try {
      final response = await _api.put(
        '/calls/$callId',
        data: {
          if (callStatus != null) 'callStatus': callStatus,
          if (duration != null) 'duration': duration,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update call: $e');
    }
  }

  // Delete call from history
  Future<Map<String, dynamic>> deleteCall(int callId) async {
    try {
      final response = await _api.delete('/calls/$callId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to delete call: $e');
    }
  }
}
