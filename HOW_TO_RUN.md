# How to Run MyChat

## 🚀 Quick Start (3 Steps)

### Step 1: Navigate to Project
```bash
cd flutter_application_1
```

### Step 2: Get Dependencies
```bash
flutter pub get
```

### Step 3: Run the App
```bash
flutter run
```

That's it! The app should now be running on your device/emulator.

## 📱 Platform-Specific Instructions

### Android

#### Using Emulator
1. Open Android Studio
2. Start an Android emulator (AVD Manager)
3. Run: `flutter run`

#### Using Physical Device
1. Enable Developer Options on your Android device
2. Enable USB Debugging
3. Connect device via USB
4. Run: `flutter run`

### iOS (macOS only)

#### Using Simulator
1. Open Xcode
2. Open Simulator (Xcode > Open Developer Tool > Simulator)
3. Run: `flutter run`

#### Using Physical Device
1. Connect iPhone/iPad via USB
2. Trust the computer on your device
3. Run: `flutter run`

### Web (Chrome)

```bash
flutter run -d chrome
```

Or specify the web server port:
```bash
flutter run -d chrome --web-port=8080
```

### Windows

```bash
flutter run -d windows
```

### macOS

```bash
flutter run -d macos
```

### Linux

```bash
flutter run -d linux
```

## 🔧 Troubleshooting

### Problem: "No devices found"

**Solution:**
```bash
flutter devices
```
This will show all available devices. Make sure at least one is connected.

### Problem: "Pub get failed"

**Solution:**
```bash
flutter clean
flutter pub get
```

### Problem: Build errors

**Solution:**
```bash
flutter doctor
```
This will check your Flutter installation and show any issues.

### Problem: "Gradle build failed" (Android)

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Problem: "CocoaPods error" (iOS)

**Solution:**
```bash
cd ios
pod install
cd ..
flutter run
```

## 🎯 Running Specific Configurations

### Debug Mode (Default)
```bash
flutter run
```

### Release Mode (Optimized)
```bash
flutter run --release
```

### Profile Mode (Performance Testing)
```bash
flutter run --profile
```

## 📊 Useful Commands

### Check Flutter Installation
```bash
flutter doctor -v
```

### List All Devices
```bash
flutter devices
```

### Clean Build Files
```bash
flutter clean
```

### Update Dependencies
```bash
flutter pub upgrade
```

### Run on Specific Device
```bash
flutter run -d <device-id>
```

Example:
```bash
flutter run -d chrome
flutter run -d emulator-5554
flutter run -d iPhone-14-Pro
```

## 🔥 Hot Reload & Hot Restart

While the app is running:

### Hot Reload (Fast)
- Press `r` in terminal
- Or save file in VS Code (if enabled)
- Updates UI without losing state

### Hot Restart (Full)
- Press `R` in terminal
- Restarts app completely
- Resets all state

### Quit App
- Press `q` in terminal

## 🎨 Development Tips

### Enable Hot Reload in VS Code
1. Open Settings (Ctrl+,)
2. Search "flutter hot reload"
3. Enable "Flutter: Hot Reload On Save"

### View Logs
```bash
flutter logs
```

### Analyze Code
```bash
flutter analyze
```

### Format Code
```bash
flutter format lib/
```

### Run Tests
```bash
flutter test
```

## 📱 Recommended Setup

### For Android Development
1. Android Studio installed
2. Android SDK installed
3. At least one AVD (emulator) created
4. USB debugging enabled on physical device

### For iOS Development (macOS only)
1. Xcode installed
2. iOS Simulator installed
3. CocoaPods installed (`sudo gem install cocoapods`)
4. Apple Developer account (for physical device)

### For Web Development
1. Chrome browser installed
2. Web support enabled (`flutter config --enable-web`)

### For Desktop Development
1. Windows: Visual Studio 2019 or later
2. macOS: Xcode
3. Linux: Required libraries installed

## 🚀 First Run Checklist

- [ ] Flutter SDK installed
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Device/emulator connected
- [ ] No errors in `flutter doctor`
- [ ] Project builds successfully

## 📖 What to Expect

When you run the app, you should see:

1. **Home Screen** with 6 demo groups
2. **Pinned section** with 2 groups
3. **All chats section** with 4 groups
4. **Floating action button** to create new groups

### Try These Features:
1. Tap any group to open chat
2. See different UI for each group type
3. Tap info icon to see group settings
4. Try sharing via link or QR code
5. Create a new group
6. Pin/unpin groups
7. Delete a group

## 🎯 Performance Tips

### For Better Performance:
1. Use release mode for testing performance
2. Use profile mode for debugging performance
3. Close other apps while running
4. Use physical device for accurate testing

### For Faster Development:
1. Use hot reload instead of hot restart
2. Keep emulator/simulator running
3. Use incremental builds
4. Enable hot reload on save

## 📚 Additional Resources

### Flutter Documentation
- [Flutter.dev](https://flutter.dev)
- [Dart.dev](https://dart.dev)

### Riverpod Documentation
- [Riverpod.dev](https://riverpod.dev)

### Project Documentation
- `README_MYCHAT.md` - Full documentation
- `QUICK_START_MYCHAT.md` - Quick start guide
- `FEATURES_SHOWCASE.md` - Features overview
- `APP_STRUCTURE.md` - Architecture guide
- `VISUAL_GUIDE.md` - UI mockups

## 🆘 Getting Help

### If you encounter issues:

1. Check `flutter doctor` output
2. Read error messages carefully
3. Clean and rebuild project
4. Check Flutter version compatibility
5. Search Flutter documentation
6. Check Stack Overflow

### Common Error Solutions:

**"Target of URI doesn't exist"**
- Run `flutter pub get`

**"Gradle build failed"**
- Update Android SDK
- Check `android/build.gradle` settings

**"CocoaPods not installed"**
- Run `sudo gem install cocoapods`

**"No devices found"**
- Start emulator/simulator
- Connect physical device
- Enable USB debugging

## ✅ Success Indicators

You'll know the app is running correctly when:

- ✅ No red error screens
- ✅ Home screen displays with groups
- ✅ You can navigate between screens
- ✅ Groups show gradient avatars
- ✅ Unread counters are visible
- ✅ You can create new groups
- ✅ Different group types show different UIs

## 🎉 Enjoy MyChat!

Once running, explore all the features:
- Browse different group types
- Create custom groups
- Share groups via link/QR
- Pin important groups
- Experience dynamic UIs

---

**Happy Coding!** 🚀
