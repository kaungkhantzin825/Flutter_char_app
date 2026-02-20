# MyChat - API Integration Guide

## ✅ Backend Integration Complete!

Your Flutter app is now fully configured to connect with your Node.js backend!

## 📁 Files Created

### Configuration (1 file)
- `lib/config/api_config.dart` - API endpoints and configuration

### Services (8 files)
1. `lib/services/api_service.dart` - Base HTTP client (Dio)
2. `lib/services/auth_service.dart` - Authentication (login/register/logout)
3. `lib/services/socket_service.dart` - Real-time Socket.IO
4. `lib/services/chat_service.dart` - Chat management
5. `lib/services/message_service.dart` - Messaging
6. `lib/services/user_service.dart` - User profile
7. `lib/services/contact_service.dart` - Contacts
8. `lib/services/call_service.dart` - Calls

### Screens (2 files)
1. `lib/screens/login_screen.dart` - Login UI
2. `lib/screens/register_screen.dart` - Registration UI

### Updated Files (2 files)
1. `lib/main.dart` - Added auth checker
2. `pubspec.yaml` - Added dependencies

## 🔧 Configuration

### 1. Update API Base URL

Edit `lib/config/api_config.dart`:

```dart
// For local development
static const String baseUrl = 'http://localhost:3000/api';
static const String socketUrl = 'http://localhost:3000';

// For Android Emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';
static const String socketUrl = 'http://10.0.2.2:3000';

// For iOS Simulator
static const String baseUrl = 'http://localhost:3000/api';
static const String socketUrl = 'http://localhost:3000';

// For Physical Device (replace with your computer's IP)
static const String baseUrl = 'http://192.168.1.100:3000/api';
static const String socketUrl = 'http://192.168.1.100:3000';
```

### 2. Install Dependencies

```bash
cd flutter_application_1
flutter pub get
```

### 3. Start Your Backend

```bash
cd backend_node
npm start
```

The backend should be running on `http://localhost:3000`

## 🚀 How to Use

### Authentication

#### Register New User
```dart
import 'package:flutter_application_1/services/auth_service.dart';

try {
  final result = await AuthService().register(
    username: 'johndoe',
    email: 'john@example.com',
    password: 'password123',
    fullName: 'John Doe',
  );
  print('Registered: ${result['user']}');
} catch (e) {
  print('Error: $e');
}
```

#### Login
```dart
try {
  final result = await AuthService().login(
    username: 'johndoe',
    password: 'password123',
  );
  print('Logged in: ${result['user']}');
} catch (e) {
  print('Error: $e');
}
```

#### Logout
```dart
await AuthService().logout();
```

### Chats

#### Get All Chats
```dart
import 'package:flutter_application_1/services/chat_service.dart';

final chats = await ChatService().getChats();
print('Chats: $chats');
```

#### Create Group Chat
```dart
final chat = await ChatService().createChat(
  name: 'Tech Team',
  isGroup: true,
  groupType: 'general',
  description: 'Team discussions',
  members: [2, 3, 4], // User IDs
);
```

#### Update Chat (Pin/Mute/Archive)
```dart
await ChatService().updateChat(
  chatId,
  isPinned: true,
  isMuted: false,
  isArchived: false,
);
```

### Messages

#### Get Messages
```dart
import 'package:flutter_application_1/services/message_service.dart';

final messages = await MessageService().getMessages(
  chatId,
  limit: 50,
  offset: 0,
);
```

#### Send Text Message
```dart
await MessageService().sendMessage(
  chatId: chatId,
  message: 'Hello World!',
  messageType: 'text',
);
```

#### Send Product Message
```dart
await MessageService().sendMessage(
  chatId: chatId,
  message: 'iPhone 15 Pro',
  messageType: 'product',
  metadata: {
    'price': '\$999',
    'image': 'https://example.com/iphone.jpg',
    'rating': 4.8,
    'stock': 'In Stock',
  },
);
```

### Real-Time Socket.IO

#### Connect to Socket
```dart
import 'package:flutter_application_1/services/socket_service.dart';

await SocketService().connect();
```

#### Join Chat Room
```dart
SocketService().joinChat(chatId);
```

#### Listen for New Messages
```dart
SocketService().onNewMessage((data) {
  print('New message: $data');
  // Update UI with new message
});
```

#### Send Message via Socket
```dart
SocketService().sendMessage(
  chatId: chatId,
  userId: userId,
  message: 'Hello!',
  messageType: 'text',
);
```

#### Typing Indicator
```dart
// Start typing
SocketService().sendTyping(
  chatId: chatId,
  userId: userId,
  username: 'John',
);

// Stop typing
SocketService().stopTyping(
  chatId: chatId,
  userId: userId,
);

// Listen for typing
SocketService().onUserTyping((data) {
  print('${data['username']} is typing...');
});
```

### Contacts

#### Get Contacts
```dart
import 'package:flutter_application_1/services/contact_service.dart';

final contacts = await ContactService().getContacts();
```

#### Add Contact
```dart
await ContactService().addContact(userId);
```

### Calls

#### Get Call History
```dart
import 'package:flutter_application_1/services/call_service.dart';

final calls = await CallService().getCallHistory();
```

#### Initiate Call
```dart
await CallService().initiateCall(
  receiverId: userId,
  chatId: chatId,
  callType: 'video', // or 'voice'
);
```

### User Profile

#### Get Profile
```dart
import 'package:flutter_application_1/services/user_service.dart';

final profile = await UserService().getProfile();
```

#### Update Profile
```dart
await UserService().updateProfile(
  fullName: 'John Doe',
  bio: 'Flutter Developer',
  phone: '+1234567890',
);
```

#### Search Users
```dart
final users = await UserService().searchUsers('john');
```

## 📊 Message Types

Your backend supports these message types:

| Type | Value | Use Case |
|------|-------|----------|
| Text | `text` | Regular messages |
| Image | `image` | Image sharing |
| Video | `video` | Video sharing |
| Audio | `audio` | Voice messages |
| File | `file` | Document sharing |
| Product | `product` | E-commerce |
| Movie | `movie` | Movie recommendations |
| Job | `job` | Job postings |
| Live Event | `liveEvent` | Live streaming |

## 🎯 Group Types

| Type | Value | Description |
|------|-------|-------------|
| E-commerce | `ecommerce` | Product sharing |
| Movies | `movies` | Entertainment |
| Jobs | `jobs` | Job listings |
| Videos | `videos` | Video content |
| Live Events | `liveEvents` | Live streaming |
| General | `general` | Standard chat |

## 🔐 Authentication Flow

```
1. User opens app
   ↓
2. Check if token exists (AuthChecker)
   ↓
3a. Token exists → MainScreen
3b. No token → LoginScreen
   ↓
4. User logs in/registers
   ↓
5. Token saved securely
   ↓
6. Socket.IO connects
   ↓
7. Navigate to MainScreen
```

## 🌐 Network Configuration

### Find Your Computer's IP Address

**Windows:**
```bash
ipconfig
# Look for IPv4 Address
```

**Mac/Linux:**
```bash
ifconfig
# Look for inet address
```

**Example:** `192.168.1.100`

### Update API Config

```dart
// lib/config/api_config.dart
static const String baseUrl = 'http://192.168.1.100:3000/api';
static const String socketUrl = 'http://192.168.1.100:3000';
```

## 🔧 Troubleshooting

### Connection Refused

**Problem:** Cannot connect to backend

**Solutions:**
1. Check backend is running (`npm start`)
2. Verify correct IP address
3. Check firewall settings
4. For Android emulator, use `10.0.2.2` instead of `localhost`

### 401 Unauthorized

**Problem:** API returns 401 error

**Solutions:**
1. Check if user is logged in
2. Verify token is valid
3. Re-login if token expired

### Socket Not Connecting

**Problem:** Real-time features not working

**Solutions:**
1. Check Socket.IO URL is correct
2. Verify backend Socket.IO is running
3. Check network connectivity
4. Call `SocketService().connect()` after login

## 📱 Testing

### 1. Test Authentication

```dart
// Register
final user = await AuthService().register(
  username: 'testuser',
  email: 'test@example.com',
  password: 'test123',
  fullName: 'Test User',
);

// Login
final login = await AuthService().login(
  username: 'testuser',
  password: 'test123',
);
```

### 2. Test Chat Creation

```dart
final chat = await ChatService().createChat(
  name: 'Test Group',
  isGroup: true,
  groupType: 'general',
);
```

### 3. Test Messaging

```dart
await MessageService().sendMessage(
  chatId: 1,
  message: 'Test message',
  messageType: 'text',
);
```

### 4. Test Socket.IO

```dart
await SocketService().connect();
SocketService().joinChat(1);
SocketService().onNewMessage((data) {
  print('Received: $data');
});
```

## 🎯 Next Steps

1. ✅ Backend is running
2. ✅ Flutter app configured
3. ✅ Dependencies installed
4. ✅ API services created
5. ✅ Authentication screens added
6. ✅ Socket.IO configured

### Now You Can:

- Run the app and test login/register
- Create groups and send messages
- Test real-time messaging
- Integrate with existing UI screens
- Add more features as needed

## 📚 API Documentation

Full API documentation available in:
- `backend_node/API_ENDPOINTS.md`
- `backend_node/POSTMAN_API_DOCUMENTATION.md`

## 🔗 Useful Links

- Backend: `http://localhost:3000`
- API: `http://localhost:3000/api`
- Health Check: `http://localhost:3000/api/health`

---

**Your Flutter app is now connected to your Node.js backend!** 🎉

Start the backend, run the app, and test the integration!
