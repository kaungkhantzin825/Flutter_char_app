import 'package:dio/dio.dart';
import 'api_service.dart';

class VideoService {
  final ApiService _apiService = ApiService();

  // Get videos for a chat
  Future<List<dynamic>> getVideos(
    int chatId, {
    String? category,
    String? sortBy,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;
      if (sortBy != null) queryParams['sortBy'] = sortBy;

      final response = await _apiService.dio.get(
        '/videos/$chatId/videos',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get single video
  Future<Map<String, dynamic>> getVideo(int chatId, int videoId) async {
    try {
      final response = await _apiService.dio.get('/videos/$chatId/videos/$videoId');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create video (admin only)
  Future<Map<String, dynamic>> createVideo(
    int chatId, {
    required String title,
    required String videoUrl,
    String? description,
    String? thumbnailUrl,
    int? duration,
    String? category,
    List<String>? tags,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/videos/$chatId/videos',
        data: {
          'title': title,
          'videoUrl': videoUrl,
          'description': description,
          'thumbnailUrl': thumbnailUrl,
          'duration': duration,
          'category': category,
          'tags': tags,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update video (admin only)
  Future<Map<String, dynamic>> updateVideo(
    int chatId,
    int videoId, {
    String? title,
    String? videoUrl,
    String? description,
    String? thumbnailUrl,
    int? duration,
    String? category,
    List<String>? tags,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/videos/$chatId/videos/$videoId',
        data: {
          'title': title,
          'videoUrl': videoUrl,
          'description': description,
          'thumbnailUrl': thumbnailUrl,
          'duration': duration,
          'category': category,
          'tags': tags,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete video (admin only)
  Future<void> deleteVideo(int chatId, int videoId) async {
    try {
      await _apiService.dio.delete('/videos/$chatId/videos/$videoId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Like video
  Future<void> likeVideo(int chatId, int videoId) async {
    try {
      await _apiService.dio.post('/videos/$chatId/videos/$videoId/like');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Add comment
  Future<Map<String, dynamic>> addComment(
    int chatId,
    int videoId, {
    required String comment,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/videos/$chatId/videos/$videoId/comments',
        data: {'comment': comment},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get comments
  Future<List<dynamic>> getComments(int chatId, int videoId) async {
    try {
      final response = await _apiService.dio.get('/videos/$chatId/videos/$videoId/comments');
      return response.data as List<dynamic>;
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
