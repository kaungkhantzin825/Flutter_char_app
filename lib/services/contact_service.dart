import 'api_service.dart';

class ContactService {
  final _api = ApiService();

  // Get all contacts
  Future<List<dynamic>> getContacts() async {
    try {
      final response = await _api.get('/contacts');
      return response.data['contacts'] as List;
    } catch (e) {
      throw Exception('Failed to load contacts: $e');
    }
  }

  // Add contact
  Future<Map<String, dynamic>> addContact(int userId) async {
    try {
      final response = await _api.post(
        '/contacts/add',
        data: {'userId': userId},
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to add contact: $e');
    }
  }

  // Get contact details
  Future<Map<String, dynamic>> getContactDetails(int userId) async {
    try {
      final response = await _api.get('/contacts/$userId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load contact details: $e');
    }
  }
}
