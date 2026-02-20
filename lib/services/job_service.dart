import 'package:dio/dio.dart';
import 'api_service.dart';

class JobService {
  final ApiService _apiService = ApiService();

  // Get jobs for a chat
  Future<List<dynamic>> getJobs(
    int chatId, {
    String? jobType,
    String? experienceLevel,
    bool? active,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (jobType != null) queryParams['jobType'] = jobType;
      if (experienceLevel != null) queryParams['experienceLevel'] = experienceLevel;
      if (active != null) queryParams['active'] = active.toString();

      final response = await _apiService.dio.get(
        '/jobs/$chatId/jobs',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create job (admin only)
  Future<Map<String, dynamic>> createJob(
    int chatId, {
    required String title,
    required String company,
    String? description,
    String? requirements,
    String? salaryRange,
    String? location,
    String? jobType,
    String? experienceLevel,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/jobs/$chatId/jobs',
        data: {
          'title': title,
          'company': company,
          'description': description,
          'requirements': requirements,
          'salaryRange': salaryRange,
          'location': location,
          'jobType': jobType,
          'experienceLevel': experienceLevel,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update job (admin only)
  Future<Map<String, dynamic>> updateJob(
    int chatId,
    int jobId, {
    String? title,
    String? company,
    String? description,
    String? requirements,
    String? salaryRange,
    String? location,
    String? jobType,
    String? experienceLevel,
    bool? isActive,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/jobs/$chatId/jobs/$jobId',
        data: {
          'title': title,
          'company': company,
          'description': description,
          'requirements': requirements,
          'salaryRange': salaryRange,
          'location': location,
          'jobType': jobType,
          'experienceLevel': experienceLevel,
          'isActive': isActive,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete job (admin only)
  Future<void> deleteJob(int chatId, int jobId) async {
    try {
      await _apiService.dio.delete('/jobs/$chatId/jobs/$jobId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Submit application
  Future<Map<String, dynamic>> submitApplication(
    int chatId, {
    required int jobId,
    required String fullName,
    required String email,
    String? phone,
    String? resumeUrl,
    String? coverLetter,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/jobs/$chatId/applications',
        data: {
          'jobId': jobId,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'resumeUrl': resumeUrl,
          'coverLetter': coverLetter,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get applications
  Future<List<dynamic>> getApplications(
    int chatId, {
    String? status,
    int? jobId,
    bool? myApplications,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (jobId != null) queryParams['jobId'] = jobId.toString();
      if (myApplications != null) queryParams['myApplications'] = myApplications.toString();

      final response = await _apiService.dio.get(
        '/jobs/$chatId/applications',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update application status (admin only)
  Future<Map<String, dynamic>> updateApplicationStatus(
    int chatId,
    int applicationId, {
    required String status,
    String? notes,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/jobs/$chatId/applications/$applicationId/status',
        data: {
          'status': status,
          'notes': notes,
        },
      );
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
