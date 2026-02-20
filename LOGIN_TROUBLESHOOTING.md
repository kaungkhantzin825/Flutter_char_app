# Login Error - Troubleshooting Guide

## ❌ "Login failed" Error

This error occurs when the Flutter app cannot connect to your backend server.

## ✅ Quick Fix

### Step 1: Make Sure Backend is Running

Open a terminal and start your backend:

```bash
cd backend_node
npm start
```

You should see:
```
🚀 Server running on http://localhost:3000
📡 API available at http://localhost:3000/api
```

### Step 2: Update API URL for Android Emulator

The API config has been updated to use `10.0.2.2` instead of `localhost` for Android emulator.

**File:** `lib/config/api_config.dart`

```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
static const String socketUrl = 'http://10.0.2.2:3000';
```

### Step 3: Restart the App

```bash
# Stop the app (press 'q' in terminal or stop from IDE)
# Then run again
flutter run
```

## 🔧 Different Platforms

### Android Emulator (Current)
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

### iOS Simulator
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### Physical Device
Find your computer's IP address:

**Windows:**
```bash
ipconfig
# Look for IPv4 Address (e.g., 192.168.1.100)
```

**Mac/Linux:**
```bash
ifconfig
# Look for inet address
```

Then update:
```dart
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

## 🧪 Test Backend Connection

### 1. Test from Browser
Open: `http://localhost:3000/api/health`

You should see:
```json
{
  "status": "ok",
  "message": "Chat API is running"
}
```

### 2. Test from Android Emulator Browser
Open: `http://10.0.2.2:3000/api/health`

Should show the same response.

## 📝 Create Test User

If backend is running but login fails, create a test user first:

### Option 1: Use Postman/cURL
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser2",
    "email": "test2@example.com",
    "password": "password123",
    "fullName": "Test User"
  }'
```

### Option 2: Use Register Screen
1. Tap "Register" on login screen
2. Fill in the form
3. Tap "Register" button

## 🐛 Common Errors & Solutions

### Error: "Cannot connect to server"
**Cause:** Backend is not running or wrong URL

**Solution:**
1. Start backend: `cd backend_node && npm start`
2. Check API URL in `api_config.dart`
3. For Android emulator, use `10.0.2.2` not `localhost`

### Error: "Invalid username or password"
**Cause:** User doesn't exist or wrong credentials

**Solution:**
1. Register a new user first
2. Or use correct credentials
3. Check backend database has users

### Error: "Connection timeout"
**Cause:** Network issue or backend not responding

**Solution:**
1. Check internet connection
2. Restart backend server
3. Check firewall settings

### Error: "Registration failed"
**Cause:** Username/email already exists

**Solution:**
1. Use different username
2. Use different email
3. Check backend database

## 🔍 Debug Steps

### 1. Check Backend Logs
Look at backend terminal for errors:
```
❌ Database connection error
❌ Port already in use
```

### 2. Check Flutter Logs
Look at Flutter terminal for errors:
```
DioException: Connection refused
DioException: Timeout
```

### 3. Test API Manually
Use Postman or cURL to test:
```bash
# Health check
curl http://10.0.2.2:3000/api/health

# Register
curl -X POST http://10.0.2.2:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"test","email":"test@test.com","password":"test123","fullName":"Test"}'

# Login
curl -X POST http://10.0.2.2:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123"}'
```

## ✅ Checklist

Before trying to login:

- [ ] Backend is running (`npm start`)
- [ ] Backend shows "Server running" message
- [ ] API URL is correct for your platform
- [ ] User account exists (register first)
- [ ] Internet connection is working
- [ ] Firewall allows connections

## 🎯 Quick Test

1. **Start backend:**
   ```bash
   cd backend_node
   npm start
   ```

2. **Test in browser:**
   - Open: `http://localhost:3000/api/health`
   - Should see: `{"status":"ok"}`

3. **Register in app:**
   - Tap "Register"
   - Create account
   - Should auto-login

4. **Login:**
   - Use registered credentials
   - Should work now!

## 📱 Current Configuration

Your app is configured for:
- **Platform:** Android Emulator
- **Backend URL:** `http://10.0.2.2:3000/api`
- **Socket URL:** `http://10.0.2.2:3000`

## 🆘 Still Not Working?

1. **Restart everything:**
   ```bash
   # Stop backend (Ctrl+C)
   # Stop Flutter app (q)
   
   # Start backend
   cd backend_node
   npm start
   
   # Start Flutter
   cd flutter_application_1
   flutter run
   ```

2. **Check backend database:**
   ```bash
   # Make sure PostgreSQL is running
   # Check .env file has correct database credentials
   ```

3. **Try register instead of login:**
   - Create a new account first
   - Then try logging in

## 📚 More Help

- **API_INTEGRATION_GUIDE.md** - Complete API guide
- **BACKEND_SETUP_GUIDE.md** - Backend setup
- **backend_node/README.md** - Backend documentation

---

**Most Common Fix:** Make sure backend is running and use `10.0.2.2` for Android emulator! 🚀
