import 'package:dio/dio.dart';
import 'api_service.dart';

class EventService {
  final ApiService _apiService = ApiService();

  // Get events for a chat
  Future<List<dynamic>> getEvents(
    int chatId, {
    String? status,
    String? category,
    bool? upcoming,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (category != null) queryParams['category'] = category;
      if (upcoming != null) queryParams['upcoming'] = upcoming.toString();

      final response = await _apiService.dio.get(
        '/events/$chatId/events',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get single event
  Future<Map<String, dynamic>> getEvent(int chatId, int eventId) async {
    try {
      final response = await _apiService.dio.get('/events/$chatId/events/$eventId');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create event (admin only)
  Future<Map<String, dynamic>> createEvent(
    int chatId, {
    required String title,
    required String eventDate,
    String? description,
    String? eventTime,
    String? location,
    String? streamUrl,
    String? thumbnailUrl,
    int? maxAttendees,
    double? ticketPrice,
    String? category,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/events/$chatId/events',
        data: {
          'title': title,
          'eventDate': eventDate,
          'description': description,
          'eventTime': eventTime,
          'location': location,
          'streamUrl': streamUrl,
          'thumbnailUrl': thumbnailUrl,
          'maxAttendees': maxAttendees,
          'ticketPrice': ticketPrice,
          'category': category,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update event (admin only)
  Future<Map<String, dynamic>> updateEvent(
    int chatId,
    int eventId, {
    String? title,
    String? eventDate,
    String? description,
    String? eventTime,
    String? location,
    String? streamUrl,
    String? thumbnailUrl,
    int? maxAttendees,
    double? ticketPrice,
    String? category,
    String? status,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/events/$chatId/events/$eventId',
        data: {
          'title': title,
          'eventDate': eventDate,
          'description': description,
          'eventTime': eventTime,
          'location': location,
          'streamUrl': streamUrl,
          'thumbnailUrl': thumbnailUrl,
          'maxAttendees': maxAttendees,
          'ticketPrice': ticketPrice,
          'category': category,
          'status': status,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete event (admin only)
  Future<void> deleteEvent(int chatId, int eventId) async {
    try {
      await _apiService.dio.delete('/events/$chatId/events/$eventId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Start live stream (admin only)
  Future<Map<String, dynamic>> startEvent(int chatId, int eventId) async {
    try {
      final response = await _apiService.dio.post('/events/$chatId/events/$eventId/start');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // End live stream (admin only)
  Future<Map<String, dynamic>> endEvent(int chatId, int eventId) async {
    try {
      final response = await _apiService.dio.post('/events/$chatId/events/$eventId/end');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Register for event
  Future<Map<String, dynamic>> registerForEvent(
    int chatId,
    int eventId, {
    required String fullName,
    required String email,
    String? phone,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/events/$chatId/events/$eventId/register',
        data: {
          'fullName': fullName,
          'email': email,
          'phone': phone,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get registrations (admin only)
  Future<List<dynamic>> getRegistrations(int chatId, int eventId) async {
    try {
      final response = await _apiService.dio.get('/events/$chatId/events/$eventId/registrations');
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Cancel registration
  Future<void> cancelRegistration(int chatId, int eventId) async {
    try {
      await _apiService.dio.delete('/events/$chatId/events/$eventId/register');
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
