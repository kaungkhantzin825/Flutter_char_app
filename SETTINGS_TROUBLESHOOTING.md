# Settings Screen Troubleshooting Guide

## Error: "Failed to load profile: type 'Null' is not a subtype of type 'FutureOr<Map<String, dynamic>>'"

### Cause:
This error occurs when the backend API returns `null` or the response format is incorrect.

### Solution Applied:
1. Added null check in `UserService.getProfile()`
2. Added fallback to demo data if API fails
3. Shows error message with backend error details

### How It Works Now:

#### If Backend is Running:
- Loads real profile data from API
- Shows actual username, name, phone, bio

#### If Backend is Not Running:
- Shows demo profile data
- Displays message: "Using demo profile. Backend error: [details]"
- User can still navigate the app

## Common Issues

### 1. Backend Not Running
**Symptom**: Settings screen shows demo data with error message

**Solution**:
```bash
cd backend_node
npm start
```

**Verify**: Backend should be running on http://localhost:3000

### 2. Wrong API Response Format
**Symptom**: Error message about response format

**Expected Response**:
```json
{
  "user": {
    "id": 1,
    "username": "user",
    "full_name": "User Name",
    "avatar": "👤",
    "phone": "+1234567890",
    "bio": "Bio text",
    "email": "user@example.com",
    "status": "online"
  }
}
```

**Check Backend**: Ensure `routes/users.js` returns data in this format

### 3. Authentication Token Invalid
**Symptom**: 401 Unauthorized error

**Solution**:
1. Logout and login again
2. Check token is stored correctly
3. Verify token is sent in Authorization header

### 4. Network Connection Issues
**Symptom**: Connection timeout or refused

**Solution**:
1. Check backend is running
2. For Android emulator, use `10.0.2.2` instead of `localhost`
3. Check `api_config.dart` has correct baseUrl

## Testing the Fix

### Test 1: Backend Running
```bash
# Terminal 1: Start backend
cd backend_node
npm start

# Terminal 2: Run Flutter
cd flutter_application_1
flutter run

# Expected: Real profile data loads
```

### Test 2: Backend Not Running
```bash
# Stop backend (Ctrl+C)

# Run Flutter
cd flutter_application_1
flutter run

# Expected: Demo profile data with error message
```

### Test 3: Edit Profile
```bash
# With backend running
1. Open Settings
2. Tap Edit button
3. Update username to @testuser
4. Tap Save
5. Profile should update

# Expected: Success message, profile updates
```

## API Endpoint Check

### Test GET /api/users/me
```bash
# Get your token from login
TOKEN="your_jwt_token_here"

# Test API
curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/users/me

# Expected Response:
{
  "user": {
    "id": 1,
    "username": "user",
    "full_name": "User Name",
    ...
  }
}
```

### Test PUT /api/users/me
```bash
TOKEN="your_jwt_token_here"

curl -X PUT \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","fullName":"Test User"}' \
  http://localhost:3000/api/users/me

# Expected Response:
{
  "message": "Profile updated successfully",
  "user": { ... }
}
```

## Code Changes Made

### 1. UserService.getProfile()
**Before**:
```dart
Future<Map<String, dynamic>> getProfile() async {
  final response = await _api.get('/users/me');
  return response.data['user']; // Could be null!
}
```

**After**:
```dart
Future<Map<String, dynamic>> getProfile() async {
  final response = await _api.get('/users/me');
  final user = response.data['user'];
  if (user == null) {
    throw Exception('User data not found in response');
  }
  return user as Map<String, dynamic>;
}
```

### 2. SettingsScreen._loadProfile()
**Before**:
```dart
try {
  final profile = await _userService.getProfile();
  setState(() {
    _currentUser = profile;
    _isLoading = false;
  });
} catch (e) {
  setState(() => _isLoading = false);
  // Just show error, no fallback
}
```

**After**:
```dart
try {
  final profile = await _userService.getProfile();
  setState(() {
    _currentUser = profile;
    _isLoading = false;
  });
} catch (e) {
  // Fallback to demo data
  setState(() {
    _currentUser = {
      'id': 1,
      'username': 'user',
      'full_name': 'User',
      'avatar': '👤',
      // ... demo data
    };
    _isLoading = false;
  });
  // Show error message
}
```

## Demo Data Structure

When backend is unavailable, the app uses this demo profile:

```dart
{
  'id': 1,
  'username': 'user',
  'full_name': 'User',
  'avatar': '👤',
  'phone': null,
  'bio': null,
  'email': 'user@example.com',
  'status': 'offline',
}
```

This allows the app to:
- Display settings screen without crashing
- Show profile card with demo data
- Allow navigation to other screens
- Show clear error message about backend

## Next Steps

1. **Start Backend**: Make sure backend is running
2. **Test API**: Use curl or Postman to test `/api/users/me`
3. **Check Response**: Verify response has `{ user: {...} }` format
4. **Restart App**: Hot reload Flutter app
5. **Check Settings**: Settings should now load real data

## Still Having Issues?

### Check These:

1. **Backend Logs**: Look for errors in backend console
2. **Flutter Logs**: Check Flutter console for detailed errors
3. **Network Tab**: Use Flutter DevTools to inspect API calls
4. **Token**: Verify JWT token is valid and not expired
5. **Database**: Ensure user exists in database

### Debug Mode:

Add this to `UserService.getProfile()` for debugging:

```dart
Future<Map<String, dynamic>> getProfile() async {
  try {
    final response = await _api.get('/users/me');
    print('Response data: ${response.data}'); // Debug
    final user = response.data['user'];
    print('User data: $user'); // Debug
    if (user == null) {
      throw Exception('User data not found in response');
    }
    return user as Map<String, dynamic>;
  } catch (e) {
    print('Error in getProfile: $e'); // Debug
    throw Exception('Failed to load profile: $e');
  }
}
```

---

**Status**: ✅ FIXED - Settings screen now handles backend errors gracefully with demo data fallback!
