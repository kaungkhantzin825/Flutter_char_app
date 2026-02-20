# API Connection Test Guide

## 🧪 New Feature: API Test Screen

I've added a built-in API testing tool to help debug connection issues!

## 🚀 How to Use

### Step 1: Hot Restart the App
```bash
# In your Flutter terminal, press:
R  (capital R for full restart)
```

### Step 2: Access Test Screen

On the login screen, you'll see a new button at the bottom:
**"Test API Connection"** (with a bug icon 🐛)

Tap it to open the API Test Screen.

### Step 3: Run Tests

The test screen has 3 buttons:

#### 1️⃣ Test Health Check
- Tests if backend is reachable
- URL: `http://10.0.2.2:3000/api/health`
- Should return: `{"status":"ok"}`

**If this fails:**
- Backend is not running
- Wrong URL configuration
- Network issue

#### 2️⃣ Test Register
- Creates a new test user
- Tests registration endpoint
- Auto-generates unique username

**If this succeeds:**
- Backend is working!
- Database is connected
- Registration works

#### 3️⃣ Test Login (testuser2)
- Tests login with: `testuser2` / `password123`
- Only works if user exists

**If this fails with 401:**
- User doesn't exist
- Run "Test Register" first
- Or create user manually

## 📊 Understanding Results

### ✅ Success Messages

**Health Check Success:**
```
✅ SUCCESS!
Status: 200
Data: {status: ok, message: Chat API is running}
Backend is running!
```

**Login Success:**
```
✅ LOGIN SUCCESS!
Status: 200
Token: eyJhbGciOiJIUzI1NiI...
User: testuser2
Login works!
```

### ❌ Error Messages

**Connection Error:**
```
❌ CONNECTION ERROR!
Cannot connect to: http://10.0.2.2:3000/api

Solutions:
1. Start backend: cd backend_node && npm start
2. Check URL is correct
3. For Android emulator use: 10.0.2.2
4. For physical device use your PC IP
```

**401 Unauthorized:**
```
❌ LOGIN FAILED!
Status: 401 Unauthorized
User testuser2 does not exist or wrong password.
Try registering first!
```

## 🔧 Troubleshooting Steps

### If Health Check Fails:

**1. Check Backend is Running**
```bash
cd backend_node
npm start
```

Should see:
```
🚀 Server running on http://localhost:3000
```

**2. Test Backend in Browser**
Open: `http://localhost:3000/api/health`

Should see:
```json
{"status":"ok","message":"Chat API is running"}
```

**3. Check API URL**
File: `lib/config/api_config.dart`

For Android Emulator:
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

For Physical Device:
```dart
static const String baseUrl = 'http://YOUR_PC_IP:3000/api';
```

### If Login Fails (401):

**Option 1: Use Test Register**
1. Tap "Test Register" button
2. It creates a new user
3. Then try login again

**Option 2: Create testuser2 Manually**

Using cURL:
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser2",
    "email": "test2@example.com",
    "password": "password123",
    "fullName": "Test User 2"
  }'
```

Using Postman:
- POST `http://localhost:3000/api/auth/register`
- Body (JSON):
```json
{
  "username": "testuser2",
  "email": "test2@example.com",
  "password": "password123",
  "fullName": "Test User 2"
}
```

## 🎯 Quick Fix Workflow

1. **Start Backend**
   ```bash
   cd backend_node
   npm start
   ```

2. **Hot Restart App**
   - Press `R` in Flutter terminal

3. **Run Health Check**
   - Tap "Test API Connection"
   - Tap "1. Test Health Check"
   - Should see ✅ SUCCESS

4. **Register a User**
   - Tap "2. Test Register"
   - Should see ✅ REGISTER SUCCESS

5. **Test Login**
   - Tap "3. Test Login"
   - Should see ✅ LOGIN SUCCESS

6. **Go Back and Login**
   - Tap back button
   - Use the credentials from register
   - Login should work!

## 📱 Current Configuration

The test screen shows your current config:
```
Base URL: http://10.0.2.2:3000/api
Socket URL: http://10.0.2.2:3000
```

This is correct for Android Emulator.

## 🔍 What Each Test Does

### Health Check
```dart
GET http://10.0.2.2:3000/api/health
```
- Tests basic connectivity
- No authentication needed
- Should always work if backend is running

### Register
```dart
POST http://10.0.2.2:3000/api/auth/register
Body: {
  "username": "testuser1234567890",
  "email": "test1234567890@example.com",
  "password": "password123",
  "fullName": "Test User"
}
```
- Creates a new user
- Auto-generates unique username
- Returns JWT token

### Login
```dart
POST http://10.0.2.2:3000/api/auth/login
Body: {
  "username": "testuser2",
  "password": "password123"
}
```
- Tests login with specific user
- Returns JWT token if successful
- Returns 401 if user doesn't exist

## ✅ Success Checklist

- [ ] Backend is running
- [ ] Health check passes (✅)
- [ ] Register works (✅)
- [ ] Login works (✅)
- [ ] Can login from main screen

## 🎉 Once All Tests Pass

1. Go back to login screen
2. Use any registered credentials
3. Login should work!

Or tap "Register" to create your own account.

## 📚 More Help

- **LOGIN_TROUBLESHOOTING.md** - Detailed troubleshooting
- **API_INTEGRATION_GUIDE.md** - Complete API guide
- **BACKEND_SETUP_GUIDE.md** - Backend setup

---

**Use the API Test Screen to quickly diagnose connection issues!** 🧪🔧
