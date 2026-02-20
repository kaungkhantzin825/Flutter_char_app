import 'package:dio/dio.dart';
import 'api_service.dart';

class AdminService {
  final ApiService _apiService = ApiService();

  // Get all members of a group
  Future<Map<String, dynamic>> getMembers(int chatId) async {
    try {
      final response = await _apiService.dio.get('/admin/$chatId/members');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Promote member to admin
  Future<Map<String, dynamic>> promoteMember(int chatId, int userId) async {
    try {
      final response = await _apiService.dio.put('/admin/$chatId/members/$userId/promote');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Demote admin to member
  Future<Map<String, dynamic>> demoteMember(int chatId, int userId) async {
    try {
      final response = await _apiService.dio.put('/admin/$chatId/members/$userId/demote');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Remove member from group
  Future<Map<String, dynamic>> removeMember(int chatId, int userId) async {
    try {
      final response = await _apiService.dio.delete('/admin/$chatId/members/$userId');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update group settings
  Future<Map<String, dynamic>> updateGroupSettings(
    int chatId, {
    String? name,
    String? description,
    String? avatar,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/admin/$chatId/settings',
        data: {
          'name': name,
          'description': description,
          'avatar': avatar,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get group statistics
  Future<Map<String, dynamic>> getGroupStats(int chatId) async {
    try {
      final response = await _apiService.dio.get('/admin/$chatId/stats');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete group (only creator)
  Future<Map<String, dynamic>> deleteGroup(int chatId) async {
    try {
      final response = await _apiService.dio.delete('/admin/$chatId');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        final data = error.response!.data;
        if (data is Map && data.containsKey('error')) {
          return data['error'];
        }
      }
      return error.message ?? 'Network error';
    }
    return error.toString();
  }
}
