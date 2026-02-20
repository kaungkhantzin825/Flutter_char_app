# MyChat - Quick Start Guide

## 🚀 Run the App

### Option 1: Using Command Line
```bash
cd flutter_application_1
flutter run
```

### Option 2: Using VS Code
1. Open `flutter_application_1` folder in VS Code
2. Press `F5` or click "Run > Start Debugging"
3. Select your device (Android/iOS/Chrome)

### Option 3: Using Android Studio
1. Open `flutter_application_1` folder
2. Wait for Gradle sync
3. Click the green play button
4. Select your device

## 📱 App Features Overview

### Home Screen
- View all your chat groups
- Pinned groups appear at the top
- Unread message counters
- Tap any group to open chat
- Tap "+" button to create new group

### Creating a Group
1. Tap the "New Group" floating button
2. Select an emoji avatar
3. Enter group name and description
4. Choose group type:
   - 🛒 E-commerce (for product listings)
   - 🎬 Movies & Series (for movie discussions)
   - 💼 Job Listings (for job postings)
   - 🎥 Videos (for video sharing)
   - 🔴 Live Events (for live streaming)
   - 💬 General (for regular chat)
5. Tap "Create Group"

### Group Chat Views

#### E-commerce Groups
- Browse products in a grid layout
- See product prices and ratings
- Demo products are pre-loaded

#### Movies Groups
- Featured movie banner at top
- Scrollable movie list
- Movie ratings and genres
- Play buttons for each movie

#### Job Listings Groups
- Job cards with company info
- Salary ranges and locations
- "Apply" and "Details" buttons
- Professional layout

#### Videos Groups
- Video thumbnails with duration
- Creator information
- View counts
- Play buttons

#### Live Events Groups
- Full-screen live stream view
- Live viewer count
- Real-time chat overlay
- Interactive engagement

#### General Chat Groups
- Traditional chat bubbles
- Message timestamps
- User avatars
- Clean messaging interface

### Group Info & Sharing

1. Open any group chat
2. Tap the info icon (ℹ️) in top right
3. Available options:
   - **Share Link**: Generate and share invite link
   - **QR Code**: Display QR code for scanning
   - **Pin/Unpin**: Pin group to top of list
   - **Notifications**: Manage notifications
   - **Leave Group**: Exit the group
   - **Delete Group**: Permanently delete

### Sharing a Group

#### Via Link
1. Open Group Info
2. Tap "Share Link"
3. Choose sharing method (WhatsApp, Email, etc.)
4. Link is automatically generated

#### Via QR Code
1. Open Group Info
2. Tap "QR Code"
3. Show QR code to others to scan
4. Or tap "Copy Link" to copy invite URL

## 🎨 UI Features

### Modern Design Elements
- Gradient avatars for each group
- Smooth animations
- Card-based layouts
- Material Design 3
- Clean, modern aesthetics

### Color Coding
Each group type has unique gradient colors:
- E-commerce: Purple/Violet
- Movies: Pink/Red
- Jobs: Blue/Cyan
- Videos: Green/Teal
- Live Events: Pink/Yellow
- General: Teal/Purple

## 📊 Demo Data

The app comes with 6 pre-loaded demo groups:

1. **Tech Gadgets Store** (E-commerce)
   - iPhone, MacBook, AirPods, Apple Watch

2. **Netflix & Chill** (Movies)
   - The Last of Us, Oppenheimer, Barbie, The Batman

3. **Remote Jobs Hub** (Jobs)
   - Flutter Developer, UI/UX Designer, Backend Developer

4. **Viral Videos** (Videos)
   - Travel vlogs, tutorials, cooking shows

5. **Live Concert Tonight** (Live Events)
   - Rock Festival 2024 (live streaming)

6. **General Chat** (General)
   - Regular text messaging

## 🔧 Testing Features

### Test Group Creation
1. Create a new group
2. Try different group types
3. Test emoji selection
4. Verify group appears in list

### Test Sharing
1. Generate invite link
2. Copy link to clipboard
3. Display QR code
4. Test share functionality

### Test Pin/Unpin
1. Pin a group
2. Verify it moves to "PINNED" section
3. Unpin and verify it moves back

### Test Delete
1. Delete a group
2. Confirm deletion dialog
3. Verify group is removed

## 💡 Tips

- **Pinned Groups**: Pin important groups for quick access
- **Unread Counters**: Red badges show unread message count
- **Group Types**: Choose the right type for specialized UI
- **QR Codes**: Great for in-person group invites
- **Links**: Best for remote sharing

## 🐛 Troubleshooting

### App won't run?
```bash
flutter clean
flutter pub get
flutter run
```

### Dependencies issue?
```bash
flutter pub upgrade
```

### Build errors?
```bash
flutter doctor
```

## 📱 Supported Platforms

- ✅ Android
- ✅ iOS
- ✅ Web (Chrome)
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🎯 Next Steps

1. Explore all 6 demo groups
2. Create your own groups
3. Test different group types
4. Try sharing features
5. Customize the UI (optional)

## 📚 Learn More

- Check `README_MYCHAT.md` for full documentation
- Review code in `lib/` folder
- Explore different chat views in `lib/widgets/chat_views/`

---

Enjoy using MyChat! 🎉
