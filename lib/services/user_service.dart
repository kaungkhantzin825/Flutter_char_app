import 'api_service.dart';

class UserService {
  final _api = ApiService();

  // Get current user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _api.get('/users/me');
      final user = response.data['user'];
      if (user == null) {
        throw Exception('User data not found in response');
      }
      return user as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? bio,
    String? avatar,
    String? phone,
    String? username,
  }) async {
    try {
      final response = await _api.put(
        '/users/me',
        data: {
          if (fullName != null) 'fullName': fullName,
          if (bio != null) 'bio': bio,
          if (avatar != null) 'avatar': avatar,
          if (phone != null) 'phone': phone,
          if (username != null) 'username': username,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Update status
  Future<Map<String, dynamic>> updateStatus(String status) async {
    try {
      final response = await _api.put(
        '/users/status',
        data: {'status': status},
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to update status: $e');
    }
  }

  // Search users
  Future<List<dynamic>> searchUsers(String query) async {
    try {
      final response = await _api.get(
        '/users/search',
        queryParameters: {'q': query},
      );
      return response.data['users'] as List;
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Search chats/groups
  Future<List<dynamic>> searchChats(String query) async {
    try {
      final response = await _api.get(
        '/users/search/chats',
        queryParameters: {'q': query},
      );
      return response.data['chats'] as List;
    } catch (e) {
      throw Exception('Failed to search chats: $e');
    }
  }

  // Get user by ID
  Future<Map<String, dynamic>> getUserById(int userId) async {
    try {
      final response = await _api.get('/users/$userId');
      return response.data['user'];
    } catch (e) {
      throw Exception('Failed to load user: $e');
    }
  }
}
