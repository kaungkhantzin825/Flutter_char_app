import 'package:dio/dio.dart';
import 'api_service.dart';

class MovieService {
  final ApiService _apiService = ApiService();

  // Get movies for a chat
  Future<List<dynamic>> getMovies(int chatId, {String? genre}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (genre != null) queryParams['genre'] = genre;

      final response = await _apiService.dio.get(
        '/movies/$chatId/movies',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create movie (admin only)
  Future<Map<String, dynamic>> createMovie(
    int chatId, {
    required String title,
    String? description,
    String? genre,
    int? duration,
    double? rating,
    int? releaseYear,
    String? posterUrl,
    String? trailerUrl,
    List<String>? showTimes,
    double? ticketPrice,
    int? availableSeats,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/movies/$chatId/movies',
        data: {
          'title': title,
          'description': description,
          'genre': genre,
          'duration': duration,
          'rating': rating,
          'releaseYear': releaseYear,
          'posterUrl': posterUrl,
          'trailerUrl': trailerUrl,
          'showTimes': showTimes,
          'ticketPrice': ticketPrice,
          'availableSeats': availableSeats,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update movie (admin only)
  Future<Map<String, dynamic>> updateMovie(
    int chatId,
    int movieId, {
    String? title,
    String? description,
    String? genre,
    int? duration,
    double? rating,
    int? releaseYear,
    String? posterUrl,
    String? trailerUrl,
    List<String>? showTimes,
    double? ticketPrice,
    int? availableSeats,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/movies/$chatId/movies/$movieId',
        data: {
          'title': title,
          'description': description,
          'genre': genre,
          'duration': duration,
          'rating': rating,
          'releaseYear': releaseYear,
          'posterUrl': posterUrl,
          'trailerUrl': trailerUrl,
          'showTimes': showTimes,
          'ticketPrice': ticketPrice,
          'availableSeats': availableSeats,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete movie (admin only)
  Future<void> deleteMovie(int chatId, int movieId) async {
    try {
      await _apiService.dio.delete('/movies/$chatId/movies/$movieId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create booking
  Future<Map<String, dynamic>> createBooking(
    int chatId, {
    required int movieId,
    required int seats,
    required String showTime,
    String? phone,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/movies/$chatId/bookings',
        data: {
          'movieId': movieId,
          'seats': seats,
          'showTime': showTime,
          'phone': phone,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get bookings
  Future<List<dynamic>> getBookings(int chatId, {String? status, bool? myBookings}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (myBookings != null) queryParams['myBookings'] = myBookings.toString();

      final response = await _apiService.dio.get(
        '/movies/$chatId/bookings',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Confirm booking (admin only)
  Future<Map<String, dynamic>> confirmBooking(int chatId, int bookingId) async {
    try {
      final response = await _apiService.dio.put('/movies/$chatId/bookings/$bookingId/confirm');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(int chatId, int bookingId) async {
    try {
      final response = await _apiService.dio.put('/movies/$chatId/bookings/$bookingId/cancel');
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
