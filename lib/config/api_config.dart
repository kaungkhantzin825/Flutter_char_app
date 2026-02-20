class ApiConfig {
  // Base URL - Change this to your backend server IP/domain
  // IMPORTANT: For Android Emulator, use 10.0.2.2 instead of localhost
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  // For Android Emulator, use: http://10.0.2.2:3000/api
  // For iOS Simulator, use: http://localhost:3000/api
  // For Physical Device, use: http://YOUR_COMPUTER_IP:3000/api
  // Example: http://192.168.1.100:3000/api
  
  // Socket.IO URL
  static const String socketUrl = 'http://10.0.2.2:3000';
  
  // API Endpoints
  static const String auth = '/auth';
  static const String users = '/users';
  static const String chats = '/chats';
  static const String messages = '/messages';
  static const String calls = '/calls';
  static const String contacts = '/contacts';
  static const String upload = '/upload';
  
  // Full URLs
  static String get authUrl => '$baseUrl$auth';
  static String get usersUrl => '$baseUrl$users';
  static String get chatsUrl => '$baseUrl$chats';
  static String get messagesUrl => '$baseUrl$messages';
  static String get callsUrl => '$baseUrl$calls';
  static String get contactsUrl => '$baseUrl$contacts';
  static String get uploadUrl => '$baseUrl$upload';
  
  // Timeout durations
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
  
  static Map<String, String> headersWithAuth(String token) => {
        ...headers,
        'Authorization': 'Bearer $token',
      };
}
