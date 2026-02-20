import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  String _result = 'Tap a button to test';
  bool _isLoading = false;
  final _dio = Dio();

  Future<void> _testHealth() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing health endpoint...';
    });

    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl.replaceAll('/api', '')}/api/health',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      
      setState(() {
        _result = '✅ SUCCESS!\n\n'
            'Status: ${response.statusCode}\n'
            'Data: ${response.data}\n\n'
            'Backend is running!';
      });
    } catch (e) {
      setState(() {
        _result = '❌ FAILED!\n\n'
            'Error: $e\n\n'
            'Backend is NOT running or wrong URL.\n\n'
            'Current URL: ${ApiConfig.baseUrl}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testLogin() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing login...';
    });

    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/auth/login',
        data: {
          'username': 'testuser2',
          'password': 'password123',
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      
      setState(() {
        _result = '✅ LOGIN SUCCESS!\n\n'
            'Status: ${response.statusCode}\n'
            'Token: ${response.data['token']?.substring(0, 20)}...\n'
            'User: ${response.data['user']['username']}\n\n'
            'Login works!';
      });
    } on DioException catch (e) {
      setState(() {
        if (e.type == DioExceptionType.connectionError) {
          _result = '❌ CONNECTION ERROR!\n\n'
              'Cannot connect to:\n${ApiConfig.baseUrl}\n\n'
              'Solutions:\n'
              '1. Start backend: cd backend_node && npm start\n'
              '2. Check URL is correct\n'
              '3. For Android emulator use: 10.0.2.2\n'
              '4. For physical device use your PC IP';
        } else if (e.response?.statusCode == 401) {
          _result = '❌ LOGIN FAILED!\n\n'
              'Status: 401 Unauthorized\n'
              'Message: ${e.response?.data}\n\n'
              'User testuser2 does not exist or wrong password.\n'
              'Try registering first!';
        } else {
          _result = '❌ ERROR!\n\n'
              'Type: ${e.type}\n'
              'Message: ${e.message}\n'
              'Response: ${e.response?.data}';
        }
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testRegister() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing registration...';
    });

    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}/auth/register',
        data: {
          'username': 'testuser${DateTime.now().millisecondsSinceEpoch}',
          'email': 'test${DateTime.now().millisecondsSinceEpoch}@example.com',
          'password': 'password123',
          'fullName': 'Test User',
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      
      setState(() {
        _result = '✅ REGISTER SUCCESS!\n\n'
            'Status: ${response.statusCode}\n'
            'Username: ${response.data['user']['username']}\n'
            'Token: ${response.data['token']?.substring(0, 20)}...\n\n'
            'Registration works!';
      });
    } on DioException catch (e) {
      setState(() {
        _result = '❌ REGISTER FAILED!\n\n'
            'Type: ${e.type}\n'
            'Message: ${e.message}\n'
            'Response: ${e.response?.data}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Connection Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Config
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Configuration:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Base URL: ${ApiConfig.baseUrl}'),
                  Text('Socket URL: ${ApiConfig.socketUrl}'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Test Buttons
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testHealth,
              icon: const Icon(Icons.health_and_safety),
              label: const Text('1. Test Health Check'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testRegister,
              icon: const Icon(Icons.person_add),
              label: const Text('2. Test Register'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testLogin,
              icon: const Icon(Icons.login),
              label: const Text('3. Test Login (testuser2)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),
            // Result
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: SingleChildScrollView(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Text(
                          _result,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
